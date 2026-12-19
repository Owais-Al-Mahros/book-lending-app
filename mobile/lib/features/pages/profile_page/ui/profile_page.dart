import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/core/network/api_client.dart';
import 'package:mobile/core/network/api_exception.dart';
import 'package:mobile/core/utils/validators.dart';
import 'package:mobile/features/auth/bloc/auth_bloc.dart';
import 'package:mobile/features/auth/bloc/auth_event.dart';
import 'package:mobile/features/auth/bloc/auth_state.dart';
import 'package:mobile/features/pages/colors.dart';
import 'package:mobile/features/pages/profile_page/data/profile_repository.dart';
import 'package:mobile/features/pages/profile_page/ui/logout_button.dart';
import 'package:mobile/features/pages/profile_page/ui/profile_text_field.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _repository = ProfileRepository(ApiClient());

  bool _isEditing = false; // false: ListTile , true: text field
  bool _isLoading = false; // true while the request is running

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  void _startEdit(String currentEmail) {
    _emailController.text = currentEmail;
    setState(() => _isEditing = true);
  }

  void _cancelEdit() {
    setState(() => _isEditing = false);
  }

  Future<void> _saveEmail(String currentEmail) async {
    if (!_formKey.currentState!.validate()) return;
    final newEmail = _emailController.text.trim();
    // same email -> nothing to send
    if (newEmail == currentEmail) {
      setState(() => _isEditing = false);
      return;
    }
    setState(() => _isLoading = true);
    try {
      final user = await _repository.addEmail(newEmail);
      if (!mounted) return;
      // tell AuthBloc about the new user, so every page sees the new email
      context.read<AuthBloc>().add(AuthUserUpdate(user));
      setState(() => _isEditing = false);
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

  // one row of the profile (like _myField in the old code)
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

  // the email field + Cancel / Save buttons
  Widget _buildEmailEditor(String currentEmail) {
    return Card(
      color: MyColors.color3,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: const BorderSide(color: MyColors.basicColor, width: 0.1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Form(
              key: _formKey,
              child: ProfileTextField(
                label: 'Email',
                controller: _emailController,
                readOnly: false,
                keyboardType: TextInputType.emailAddress,
                validator: Validators.validateEmail,
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                MaterialButton(
                  color: MyColors.color1,
                  disabledColor: MyColors.color1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(50),
                  ),
                  onPressed: _isLoading ? null : _cancelEdit,
                  child: const Text(
                    'Cancel',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                MaterialButton(
                  color: MyColors.basicColor,
                  disabledColor: MyColors.basicColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(50),
                  ),
                  onPressed: _isLoading ? null : () => _saveEmail(currentEmail),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: MyColors.color3,
                          ),
                        )
                      : const Text(
                          'Save',
                          style: TextStyle(
                            color: MyColors.color3,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ],
            ),
          ],
        ),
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
                    _buildTile(
                      icon: Icons.person,
                      label: 'Name',
                      value: user.name,
                    ),
                    _buildTile(
                      icon: Icons.phone,
                      label: 'Phone',
                      value: user.phone,
                    ),
                    if (_isEditing)
                      _buildEmailEditor(email)
                    else
                      _buildTile(
                        icon: Icons.email,
                        label: 'Email',
                        value: email.isEmpty ? 'Tap to add your email' : email,
                        trailing: const Icon(
                          Icons.edit,
                          color: MyColors.basicColor,
                        ),
                        onTap: () => _startEdit(email),
                      ),
                    const SizedBox(height: 10),
                    if (!_isEditing)
                      const SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: LogoutButton(),
                      ),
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
