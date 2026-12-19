import 'package:flutter/material.dart';
import 'package:mobile/core/utils/validators.dart';
import 'package:mobile/features/pages/colors.dart';
import 'package:mobile/features/pages/profile_page/ui/profile_text_field.dart';

class ChangeEmailCard extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController codeController;
  final TextEditingController emailController;
  final bool isLoading;
  final VoidCallback onCancel;
  final VoidCallback onResend;
  final VoidCallback onSave;

  const ChangeEmailCard({
    super.key,
    required this.formKey,
    required this.codeController,
    required this.emailController,
    required this.isLoading,
    required this.onCancel,
    required this.onResend,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ProfileTextField(
                label: 'Code',
                controller: codeController,
                readOnly: false,
                validator: Validators.validateCode,
                keyboardType: TextInputType.number,
              ),
              ProfileTextField(
                label: 'New email',
                controller: emailController,
                readOnly: false,
                validator: Validators.validateEmail,
                keyboardType: TextInputType.emailAddress,
              ),
              TextButton(
                onPressed: isLoading ? null : onResend,
                child: const Text('Resend code'),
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
                    onPressed: isLoading ? null : onCancel,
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
                    onPressed: isLoading ? null : onSave,
                    child: isLoading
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
      ),
    );
  }
}
