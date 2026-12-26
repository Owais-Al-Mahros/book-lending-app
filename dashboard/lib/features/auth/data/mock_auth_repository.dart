import 'package:dashboard/features/auth/data/auth_repository.dart';
import 'package:dashboard/features/auth/data/user_model.dart';

/// Used with --dart-define=USE_MOCK=true : any non-empty login works.
class MockAuthRepository implements AuthRepository {
  @override
  Future<UserModel> login(String login, String password) async {
    await Future.delayed(const Duration(milliseconds: 400));
    return const UserModel(
      id: 2,
      name: 'owner',
      email: 'owner@gmail.com',
      role: 'owner',
    );
  }

  @override
  Future<UserModel?> restoreSession() async => null;

  @override
  Future<void> logout() async {}
}
