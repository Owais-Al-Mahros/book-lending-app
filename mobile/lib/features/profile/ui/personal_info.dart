import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/features/auth/bloc/auth_bloc.dart';
import 'package:mobile/features/auth/bloc/auth_state.dart';
import 'package:mobile/features/pages/colors.dart';
import 'package:mobile/features/profile/ui/profile_text_field.dart';

class PersonalInfoPage extends StatefulWidget {
  const PersonalInfoPage({super.key});

  @override
  State<PersonalInfoPage> createState() => _PersonalInfoPageState();
}

class _PersonalInfoPageState extends State<PersonalInfoPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();

  bool _isEditing = false;
  final _nameFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _fillFromUser();
  }

  void _fillFromUser() {
    final state = context.read<AuthBloc>().state;
    if (state is AuthSuccess) {
      final user = state.user;
      _nameController.text = user.name;
      _emailController.text = user.email ?? '';
      _phoneController.text = user.phone;
    }
  }

  void _onCancel() {
    _formKey.currentState?.reset();
    _fillFromUser();
    setState(() => _isEditing = false);
  }

  void _onSave() {
    if (!_formKey.currentState!.validate()) return;

    final newName = _nameController.text.trim();
    final newEmail = _emailController.text.trim();

    setState(() => _isEditing = false);
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Saved (temporary)')));
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Personal Info'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        actions: [
          if (!_isEditing)
            TextButton(
              onPressed: () {
                setState(() => _isEditing = true);
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  _nameFocus.requestFocus();
                });
              },
              child: const Text('Edit'),
            ),
        ],
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: MyColors.backgroundColor),
        padding: EdgeInsets.all(20),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  ProfileTextField(
                    label: 'Name',
                    controller: _nameController,
                    readOnly: !_isEditing,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Name is required'
                        : null,
                    focus: _nameFocus,
                  ),
                  ProfileTextField(
                    label: 'Phone',
                    controller: _phoneController,
                    readOnly: true,
                    keyboardType: TextInputType.phone,
                  ),
                  ProfileTextField(
                    label: 'Email',
                    controller: _emailController,
                    readOnly: !_isEditing,
                    keyboardType: TextInputType.emailAddress,
                    validator: (v) {
                      final value = v?.trim() ?? '';
                      if (value.isEmpty) return null;
                      final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                          .hasMatch(value);
                      return ok ? null : 'Invalid email';
                    },
                  ),
                  Container(
                    child: _isEditing
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              MaterialButton(
                                color: Colors.red,
                                onPressed: () => _onCancel(),
                                child: Text(
                                  "Cancel",
                                  style: TextStyle(
                                    fontWeight: FontWeight(800),
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                              MaterialButton(
                                color: Colors.green,
                                onPressed: () => _onSave(),
                                child: Text(
                                  "Ok",
                                  style: TextStyle(
                                    fontWeight: FontWeight(800),
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                            ],
                          )
                        : Container(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
