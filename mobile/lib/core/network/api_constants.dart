import 'package:flutter/foundation.dart';

class ApiConstants {
  static String get baseUrl {
    const override = String.fromEnvironment('API_URL');
    if (override.isNotEmpty) return override;

    if (kIsWeb) return 'http://127.0.0.1:8000/api';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/api';
    }
    return 'http://127.0.0.1:8000/api';
  }

  static const String user = '/user';
  static const String ping = '/ping';
  static const String register = '/register';
  static const String login = '/login';
  static const String logout = '/logout';
  static const String addEmail = '/addEmail';
  static const String books = '/books';
  static const String categories = '/categories';
  static const String forgotPassword = '/forgot-password';
  static const String resetPassword = '/reset-password';
}
