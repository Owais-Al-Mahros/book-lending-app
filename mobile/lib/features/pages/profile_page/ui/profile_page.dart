import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/core/network/api_client.dart';
import 'package:mobile/core/network/api_exception.dart';
import 'package:mobile/core/utils/validators.dart';
import 'package:mobile/features/auth/bloc/auth_bloc.dart';
import 'package:mobile/features/auth/bloc/auth_event.dart';
import 'package:mobile/features/auth/bloc/auth_state.dart';
import 'package:mobile/features/pages/colors.dart';
import 'package:mobile/features/pages/profile_page/data/profile_edit_repository.dart';
import 'package:mobile/features/pages/profile_page/data/profile_repository.dart';
import 'package:mobile/features/pages/profile_page/ui/change_email_card.dart';
import 'package:mobile/features/pages/profile_page/ui/logout_button.dart';
import 'package:mobile/features/pages/profile_page/ui/profile_field_edit.dart';
import 'package:mobile/features/pages/profile_page/ui/send_code_card.dart';
import 'package:mobile/models/user.dart';

enum EditingField { none, name, email }

enum EmailStep { idle, confirmSend, enterCode }

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _nameController = TextEditingController();
  final _repository = ProfileRepository(ApiClient());
  final _nameFormKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  final codeFormKey = GlobalKey<FormState>();
  final _codeFormKey = GlobalKey<FormState>();

  EditingField _editing = EditingField.none;
  bool _isLoading = false;

  EmailStep _emailStep = EmailStep.idle;

  void _startEdit(EditingField field, String currentValue) {
    if (_isLoading) return;

    if (field == EditingField.name) {
      _nameController.text = currentValue;
    } else {
      _emailController.text = currentValue;
    }
    setState(() => _editing = field);
  }

  void _cancelEdit() => setState(() {
    _editing = EditingField.none;
    _emailStep = EmailStep.idle;
    _codeController.clear();
  });
  @override
  void dispose() {
    _emailController.dispose();
    _nameController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _saveEmail(String currentEmail) async {
    if (!_formKey.currentState!.validate()) return;
    final newEmail = _emailController.text.trim();
    if (newEmail == currentEmail) {
      setState(() => _editing = EditingField.none);
      return;
    }
    setState(() => _isLoading = true);
    try {
      final user = await _repository.addEmail(newEmail);
      if (!mounted) return;
      // tell AuthBloc about the new user, so every page sees the new email
      context.read<AuthBloc>().add(AuthUserUpdate(user));
      setState(() => _editing = EditingField.none);
      _showMessage('Email saved successfully');
    } on ApiException catch (e) {
      if (!mounted) return;
      _showMessage(e.message);
    } catch (_) {
      if (!mounted) return;
      _showMessage('An Unexpected Error Occurred!');
    }
    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _saveName(User user) async {
    if (!_nameFormKey.currentState!.validate()) return;

    final newName = _nameController.text.trim();
    if (newName == user.name) {
      _cancelEdit();
      return;
    }

    setState(() => _isLoading = true);
    try {
      final updated = await context.read<ProfileEditRepository>().updateName(
        user,
        newName,
      );
      if (!mounted) return;

      context.read<AuthBloc>().add(AuthUserUpdate(updated));
      setState(() => _editing = EditingField.none);
      _showMessage('Name saved successfully');
    } on ApiException catch (e) {
      if (!mounted) return;
      _showMessage(e.message);
    } catch (_) {
      if (!mounted) return;
      _showMessage('An Unexpected Error Occurred!');
    }
    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _sendCode(User user) async {
    setState(() => _isLoading = true);
    try {
      await context.read<ProfileEditRepository>().requestEmailCode(user);
      if (!mounted) return;
      if (_emailStep != EmailStep.enterCode) _emailController.clear();
      setState(() => _emailStep = EmailStep.enterCode);
      _showMessage('Code sent to ${user.email}');
    } on ApiException catch (e) {
      if (!mounted) return;
      _showMessage(e.message);
    } catch (_) {
      if (!mounted) return;
      _showMessage('An Unexpected Error Occurred!');
    }
    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _changeEmail(User user) async {
    print('code=[${_codeController.text}] email=[${_emailController.text}]');
    if (!_codeFormKey.currentState!.validate()) return;

    final code = _codeController.text.trim();
    final newEmail = _emailController.text.trim();

    if (newEmail == user.email) {
      _showMessage('The new email must be different from the current one');
      return;
    }

    setState(() => _isLoading = true);
    try {
      final updated = await context.read<ProfileEditRepository>().changeEmail(
        user,
        code,
        newEmail,
      );
      if (!mounted) return;
      context.read<AuthBloc>().add(AuthUserUpdate(updated));
      _cancelEdit();
      _showMessage('Email changed successfully');
    } on ApiException catch (e) {
      if (!mounted) return;
      _showMessage(e.message);
    } catch (_) {
      if (!mounted) return;
      _showMessage('An Unexpected Error Occurred!');
    }
    if (mounted) setState(() => _isLoading = false);
  }

  Widget _buildTile({
    required IconData icon,
    required String label,
    required String value,
    VoidCallback? onTap,
    Widget? trailing,
  }) {
    return Card(
      color: MyColors.color3,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: const BorderSide(color: MyColors.basicColor, width: 0.1),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: MyColors.basicColor),
        title: Text(
          label,
          style: const TextStyle(color: MyColors.hintColor, fontSize: 12),
        ),
        subtitle: Text(
          value,
          style: const TextStyle(
            color: Colors.black,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        trailing: trailing,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: MyColors.backgroundColor),
        child: SafeArea(
          child: BlocBuilder<AuthBloc, AuthState>(
            buildWhen: (previous, current) => current is AuthSuccess,
            builder: (context, state) {
              if (state is! AuthSuccess) {
                return const Center(
                  child: CircularProgressIndicator(color: MyColors.basicColor),
                );
              }
              final user = state.user;
              final email = user.email ?? '';
              return SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: MyColors.color3,
                      child: Text(
                        user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                        style: const TextStyle(
                          fontSize: 40,
                          color: MyColors.basicColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      user.name,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 30),
                    if (_editing == EditingField.name)
                      ProfileFieldEditor(
                        formKey: _nameFormKey,
                        label: 'Name',
                        controller: _nameController,
                        validator: Validators.validateName,
                        isLoading: _isLoading,
                        onCancel: _cancelEdit,
                        onSave: () => _saveName(user),
                      )
                    else
                      _buildTile(
                        icon: Icons.person,
                        label: 'Name',
                        value: user.name,
                        trailing: const Icon(
                          Icons.edit,
                          color: MyColors.basicColor,
                        ),
                        onTap: () => _startEdit(EditingField.name, user.name),
                      ),
                    _buildTile(
                      icon: Icons.phone,
                      label: 'Phone',
                      value: user.phone ?? '',
                    ),
                    if (_editing == EditingField.email &&
                        _emailStep == EmailStep.confirmSend)
                      SendCodeCard(
                        email: email,
                        isLoading: _isLoading,
                        onCancel: _cancelEdit,
                        onSend: () => _sendCode(user),
                      )
                    else if (_editing == EditingField.email &&
                        _emailStep == EmailStep.enterCode)
                      ChangeEmailCard(
                        formKey: _codeFormKey,
                        codeController: _codeController,
                        emailController: _emailController,
                        isLoading: _isLoading,
                        onCancel: _cancelEdit,
                        onResend: () => _sendCode(user),
                        onSave: () => _changeEmail(user),
                      )
                    else if (_editing == EditingField.email)
                      ProfileFieldEditor(
                        formKey: _formKey,
                        label: 'Email',
                        controller: _emailController,
                        validator: Validators.validateEmail,
                        isLoading: _isLoading,
                        onCancel: () => setState(() => _cancelEdit()),
                        onSave: () {
                          if (email.isEmpty) _saveEmail(email);
                        },
                      )
                    else
                      _buildTile(
                        icon: Icons.email,
                        label: 'Email',
                        value: email.isEmpty ? 'Tap to add your email' : email,
                        trailing: const Icon(
                          Icons.edit,
                          color: MyColors.basicColor,
                        ),
                        onTap: () {
                          _startEdit(EditingField.email, email);
                          if (email.isNotEmpty) {
                            setState(() => _emailStep = EmailStep.confirmSend);
                          }
                        },
                      ),

                    const SizedBox(height: 10),
                    if (_editing == EditingField.none)
                      const SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: LogoutButton(),
                      ),
                    const SizedBox(height: 20),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
