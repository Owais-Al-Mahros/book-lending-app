class Validators {
  static bool isEmail(String value) =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value);

  static bool isPhone(String value) => RegExp(r'^\d{10}$').hasMatch(value);

  static String? validateIdentifier(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Enter email or phone number';
    if (!isEmail(text) && !isPhone(text)) {
      return 'Enter a valid phone number or email';
    }
    return null;
  }

  static String? validateOptionalPhone(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    if (!isPhone(text)) return 'Enter a valid phone number';
    return null;
  }

  static String? validateOptionalEmail(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    if (!isEmail(text)) return 'Enter a valid email';
    return null;
  }

  static String? validatePhone(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Enter your phone number';
    if (!isPhone(text)) return 'Phone number must be 10 digits';
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Enter your password';
    if (value.length < 6) return 'At least 6 characters';
    return null;
  }

  static String? validateName(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Enter your name';
    if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(text)) {
      return 'Name must contain only letters and spaces';
    }
    return null;
  }

  static String? validateConfirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) return 'Confirm your password';
    if (value != password) return 'Passwords do not match';
    return null;
  }

  static String? validateEmail(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Enter your email';
    if (!isEmail(text)) return 'Enter a valid email';
    return null;
  }

  static String? validateCode(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Enter the code';
    if (!RegExp(r'^\d{6}$').hasMatch(text)) return 'Code must be 6 digits';
    return null;
  }
}
