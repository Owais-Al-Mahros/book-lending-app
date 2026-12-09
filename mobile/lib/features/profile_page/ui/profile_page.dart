import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/features/auth/bloc/auth_bloc.dart';
import 'package:mobile/features/auth/bloc/auth_state.dart';
import 'package:mobile/features/pages/colors.dart';
import 'package:mobile/features/profile_page/ui/logout_button.dart';
import 'package:mobile/features/profile_page/ui/profile_text_field.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _nameFocus = FocusNode();

  bool _isEditing = false;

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
      _addressController.text = '';
    }
  }

  void _onEdit() {
    setState(() => _isEditing = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _nameFocus.requestFocus();
    });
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
    final newAddress = _addressController.text.trim();
    // TODO: ابعت القيم للـ API لما يجهز

    setState(() => _isEditing = false);
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Saved (temporary)')));
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _nameFocus.dispose();
    super.dispose();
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
        actions: [
          if (!_isEditing)
            TextButton(onPressed: _onEdit, child: const Text('Edit')),
        ],
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: MyColors.backgroundColor),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                BlocBuilder<AuthBloc, AuthState>(
                  builder: (context, state) {
                    if (state is! AuthSuccess) {
                      return const SizedBox(
                        height: 120,
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    final name = state.user.name;
                    return Column(
                      children: [
                        CircleAvatar(
                          radius: 50,
                          child: Text(
                            name.isNotEmpty ? name[0].toUpperCase() : '?',
                            style: const TextStyle(fontSize: 40),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          name,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 30),
                Form(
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
                      ProfileTextField(
                        label: 'Address',
                        controller: _addressController,
                        readOnly: !_isEditing,
                        keyboardType: TextInputType.streetAddress,
                      ),
                    ],
                  ),
                ),

                // OK / Cancel وقت التعديل، و Log out وقت القراءة
                if (_isEditing)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      MaterialButton(
                        color: Colors.red,
                        onPressed: _onCancel,
                        child: const Text(
                          'Cancel',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      MaterialButton(
                        color: Colors.green,
                        onPressed: _onSave,
                        child: const Text(
                          'Ok',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ],
                  )
                else
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: Colors.black, width: 1),
                    ),
                    width: double.infinity,
                    height: 50,
                    margin: const EdgeInsets.only(top: 5),
                    child: const Center(child: LogoutButton()),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Widget _myField(Icon icon, String title, Widget page, BuildContext context) {
//   return Container(
//     decoration: BoxDecoration(
//       color: Colors.white,
//       borderRadius: BorderRadius.all(Radius.circular(15)),
//     ),
//     width: double.infinity,
//     height: 50,
//     margin: EdgeInsets.symmetric(vertical: 10),
//     child: MaterialButton(
//       onPressed: () {
//         Navigator.of(context)
//             .push(MaterialPageRoute(builder: (context) => page));
//       },
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Row(
//             children: [
//               Container(
//                 decoration: BoxDecoration(
//                   color: MyColors.color1,
//                   borderRadius: BorderRadius.all(Radius.circular(10)),
//                 ),
//                 width: 30,
//                 height: 30,
//                 child: icon,
//               ),
//               const SizedBox(width: 10),
//               Text(
//                 title,
//                 style: const TextStyle(
//                   fontSize: 15,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//             ],
//           ),
//           Icon(Icons.chevron_right_sharp, color: MyColors.hintColor),
//         ],
//       ),
//     ),
//   );
// }
