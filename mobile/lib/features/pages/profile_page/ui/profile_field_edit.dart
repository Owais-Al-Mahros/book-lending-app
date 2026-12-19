import 'package:flutter/material.dart';
import 'package:mobile/features/pages/colors.dart';
import 'package:mobile/features/pages/profile_page/ui/profile_text_field.dart';

class ProfileFieldEditor extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final String label;
  final TextEditingController controller;
  final String? Function(String?) validator;
  final TextInputType? keyboardType;
  final bool isLoading;
  final VoidCallback onCancel;
  final VoidCallback onSave;

  const ProfileFieldEditor({
    super.key,
    required this.formKey,
    required this.label,
    required this.controller,
    required this.validator,
    required this.isLoading,
    required this.onCancel,
    required this.onSave,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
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
              key: formKey,
              child: ProfileTextField(
                label: label,
                controller: controller,
                readOnly: false,
                keyboardType: TextInputType.emailAddress,
                validator: validator,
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
    );
  }
}
