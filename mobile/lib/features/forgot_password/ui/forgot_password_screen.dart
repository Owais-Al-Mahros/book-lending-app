import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/core/utils/validators.dart';
import 'package:mobile/features/forgot_password/bloc/forgot_password_bloc.dart';
import 'package:mobile/features/forgot_password/bloc/forgot_password_event.dart';
import 'package:mobile/features/forgot_password/bloc/forgot_password_state.dart';
import 'package:mobile/features/forgot_password/data/forgot_password_repository.dart';
import 'package:mobile/features/pages/colors.dart';
import 'package:mobile/features/pages/login_page/my_widgets.dart';

class ForgotPasswordScreen extends StatefulWidget {
  final String initialEmail;
  const ForgotPasswordScreen({super.key, required this.initialEmail});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailFormKey = GlobalKey<FormState>();
  final _resetFormKey = GlobalKey<FormState>();

  late final TextEditingController _emailController;
  final _codeController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _codeSent = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  Timer? _resendTimer;
  int _secondsRemaining = 0;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    _emailController.dispose();
    _codeController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _startResendCooldown() {
    _resendTimer?.cancel();
    setState(() => _secondsRemaining = 60);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsRemaining <= 1) {
        timer.cancel();
        setState(() => _secondsRemaining = 0);
      } else {
        setState(() => _secondsRemaining--);
      }
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String? _validateNewPassword(String? value) {
    if (value == null || value.isEmpty) return 'Enter your new password';
    if (value.length < 8) return 'At least 8 characters';
    return null;
  }

  void _sendCode(BuildContext blocContext) {
    if (!_emailFormKey.currentState!.validate()) return;
    blocContext.read<ForgotPasswordBloc>().add(
          ForgotPasswordCodeRequested(email: _emailController.text.trim()),
        );
  }

  void _resendCode(BuildContext blocContext) {
    if (_secondsRemaining > 0) return;
    blocContext.read<ForgotPasswordBloc>().add(
          ForgotPasswordCodeRequested(email: _emailController.text.trim()),
        );
  }

  void _submitReset(BuildContext blocContext) {
    if (!_resetFormKey.currentState!.validate()) return;
    blocContext.read<ForgotPasswordBloc>().add(
          ForgotPasswordResetSubmitted(
            email: _emailController.text.trim(),
            code: _codeController.text.trim(),
            password: _passwordController.text,
            passwordConfirmation: _confirmPasswordController.text,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ForgotPasswordBloc(context.read<ForgotPasswordRepository>()),
      child: BlocConsumer<ForgotPasswordBloc, ForgotPasswordState>(
        listener: (context, state) {
          if (state is ForgotPasswordFailure) {
            _showMessage(state.message);
          } else if (state is ForgotPasswordCodeSent) {
            _showMessage(state.message);
            setState(() => _codeSent = true);
            _startResendCooldown();
          } else if (state is ForgotPasswordResetSuccess) {
            _showMessage(state.message);
            Navigator.of(context).pop();
          }
        },
        builder: (context, state) {
          final isLoading = state is ForgotPasswordLoading;

          return Scaffold(
            body: Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                image: const DecorationImage(
                  image: AssetImage("lib/features/images/background.jpg"),
                  fit: BoxFit.cover,
                ),
                boxShadow: [
                  BoxShadow(
                    color: MyColors.color2,
                    spreadRadius: 5,
                    blurRadius: 7,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: SafeArea(
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        icon: Icon(Icons.arrow_back, color: MyColors.basicColor),
                        onPressed: isLoading ? null : () => Navigator.pop(context),
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Image.asset(
                                "lib/features/images/logo.png",
                                width: 150,
                                height: 150,
                                fit: BoxFit.cover,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _codeSent ? "Reset Password" : "Forgot Password",
                                style: TextStyle(
                                  color: MyColors.basicColor,
                                  fontFamily: "InstrumentSerif",
                                  fontSize: 38,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 24),
                                child: Text(
                                  _codeSent
                                      ? "Enter the 6-digit code sent to your email and set a new password."
                                      : "We will send a verification code to your email address.",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: MyColors.basicColor,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 18),
                              if (!_codeSent)
                                _buildEmailStep(context, isLoading)
                              else
                                _buildResetStep(context, isLoading),
                              const SizedBox(height: 10),
                              TextButton(
                                onPressed: isLoading
                                    ? null
                                    : () => Navigator.pop(context),
                                child: Text(
                                  "Back to Login",
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: MyColors.basicColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmailStep(BuildContext blocContext, bool isLoading) {
    return Form(
      key: _emailFormKey,
      child: Column(
        children: [
          MyTextField(
            hint: "Email",
            icon: Icons.email_outlined,
            controller: _emailController,
            validator: Validators.validateEmail,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 16),
          _buildPrimaryButton(
            label: "Send Code",
            isLoading: isLoading,
            onPressed: () => _sendCode(blocContext),
          ),
        ],
      ),
    );
  }

  Widget _buildResetStep(BuildContext blocContext, bool isLoading) {
    return Form(
      key: _resetFormKey,
      child: Column(
        children: [
          MyTextField(
            hint: "6-digit code",
            icon: Icons.verified_user_outlined,
            controller: _codeController,
            validator: Validators.validateCode,
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 10),
          MyTextField(
            hint: "New password",
            icon: Icons.lock,
            controller: _passwordController,
            validator: _validateNewPassword,
            obscure: _obscurePassword,
            suffix: IconButton(
              onPressed: () {
                setState(() => _obscurePassword = !_obscurePassword);
              },
              icon: Icon(
                _obscurePassword ? Icons.visibility_off : Icons.visibility,
                size: 25,
                color: MyColors.basicColor,
              ),
            ),
          ),
          const SizedBox(height: 10),
          MyTextField(
            hint: "Confirm new password",
            icon: Icons.lock_outline,
            controller: _confirmPasswordController,
            validator: (val) =>
                Validators.validateConfirmPassword(val, _passwordController.text),
            obscure: _obscureConfirmPassword,
            suffix: IconButton(
              onPressed: () {
                setState(
                    () => _obscureConfirmPassword = !_obscureConfirmPassword);
              },
              icon: Icon(
                _obscureConfirmPassword
                    ? Icons.visibility_off
                    : Icons.visibility,
                size: 25,
                color: MyColors.basicColor,
              ),
            ),
          ),
          const SizedBox(height: 16),
          _buildPrimaryButton(
            label: "Reset Password",
            isLoading: isLoading,
            onPressed: () => _submitReset(blocContext),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: (isLoading || _secondsRemaining > 0)
                ? null
                : () => _resendCode(blocContext),
            child: Text(
              _secondsRemaining > 0
                  ? "Resend code in ${_secondsRemaining}s"
                  : "Resend code",
              style: TextStyle(
                fontSize: 15,
                color: MyColors.basicColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrimaryButton({
    required String label,
    required bool isLoading,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      height: 50,
      width: 350,
      child: MaterialButton(
        onPressed: isLoading ? null : onPressed,
        disabledColor: MyColors.basicColor,
        elevation: 5,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(50),
        ),
        color: MyColors.basicColor,
        child: isLoading
            ? SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: MyColors.color3,
                ),
              )
            : Text(
                label,
                style: TextStyle(
                  color: MyColors.color3,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
      ),
    );
  }
}