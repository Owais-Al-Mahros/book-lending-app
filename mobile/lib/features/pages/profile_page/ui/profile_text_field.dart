import 'package:flutter/material.dart';
import 'package:mobile/features/pages/colors.dart';

class ProfileTextField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final bool readOnly;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final FocusNode? focus;
  const ProfileTextField({
    super.key,
    required this.label,
    required this.controller,
    required this.readOnly,
    this.validator,
    this.keyboardType,
    this.focus,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: MyColors.basicColor,
            ),
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: controller,
            readOnly: readOnly,
            validator: validator,
            keyboardType: keyboardType,
            focusNode: focus,
            decoration: InputDecoration(
              filled: true,
              fillColor: readOnly ? Colors.white70 : Colors.white,
              hintStyle: const TextStyle(color: MyColors.hintColor),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
