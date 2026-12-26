import 'package:dashboard/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

// حقل الكتابة المستخدم بكل الصفحة
class BookField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final String? Function(String?)? validator;
  final int maxLines;
  final Widget? suffix; // زر آخر الحقل، متل زر البحث

  const BookField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.validator,
    this.maxLines = 1,
    this.suffix,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      validator: validator,
      maxLines: maxLines,
      style: const TextStyle(color: AppColors.ink),
      decoration: bookDecoration(
        label: label,
        hint: hint,
        icon: icon,
        suffix: suffix,
      ),
    );
  }
}

// شكل الحقل، مشترك بين حقول الكتابة وقائمة التصنيفات
InputDecoration bookDecoration({
  required String label,
  required String hint,
  required IconData icon,
  Widget? suffix,
}) {
  return InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(color: AppColors.slate),
    hintText: hint,
    hintStyle: const TextStyle(color: Colors.grey),
    prefixIcon: Icon(icon, color: AppColors.slate),
    suffixIcon: suffix,
    filled: true,
    fillColor: Colors.white,
    enabledBorder: _border(AppColors.aqua, 1),
    focusedBorder: _border(AppColors.slate, 1.5),
    errorBorder: _border(AppColors.overdue, 1),
    focusedErrorBorder: _border(AppColors.overdue, 1.5),
  );
}

OutlineInputBorder _border(Color color, double width) {
  return OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: BorderSide(color: color, width: width),
  );
}
