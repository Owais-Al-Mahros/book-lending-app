import 'package:shared_preferences/shared_preferences.dart';

/// Keeps the login token (localStorage on the web) so a page refresh
/// does not log the owner out.
class TokenStorage {
  static const _key = 'auth_token';

  Future<String?> readToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_key);
  }

  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, token);
  }

  Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
