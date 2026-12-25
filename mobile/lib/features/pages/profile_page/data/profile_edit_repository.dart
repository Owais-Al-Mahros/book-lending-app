import 'package:mobile/core/network/api_exception.dart';
import 'package:mobile/models/user.dart';

abstract class ProfileEditRepository {
  Future<User> updateName(User user, String name);
  Future<void> requestEmailCode(User user);
  Future<User> changeEmail(User user, String code, String newEmail);
}

class MockProfileEditRepository implements ProfileEditRepository {
  @override
  Future<User> updateName(User user, String name) async {
    await Future.delayed(const Duration(seconds: 2));
    return User(id: user.id, name: name, email: user.email, phone: user.phone);
  }

  @override
  Future<void> requestEmailCode(User user) async {
    await Future.delayed(const Duration(seconds: 2));
  }

  @override
  Future<User> changeEmail(User user, String code, String newEmail) async {
    await Future.delayed(const Duration(seconds: 2));
    if (code != "123456") {
      throw const ApiException('Invalid or expired code', statusCode: 422);
    }
    if (newEmail == "test@gmail.com") {
      throw const ApiException(
        'The email has already been taken.',
        statusCode: 422,
      );
    }
    return User(
      id: user.id,
      name: user.name,
      email: newEmail,
      phone: user.phone,
    );
  }
}
