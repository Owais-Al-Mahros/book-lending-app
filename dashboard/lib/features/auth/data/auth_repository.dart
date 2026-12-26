import 'package:dashboard/features/auth/data/user_model.dart';

abstract class AuthRepository {
  /// [login] is an email or a phone number.
  /// Throws if the credentials are wrong or the user is not an owner.
  Future<UserModel> login(String login, String password);

  /// Returns the owner if a valid saved session exists, otherwise null.
  Future<UserModel?> restoreSession();

  Future<void> logout();
}
