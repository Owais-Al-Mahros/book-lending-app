import 'package:dashboard/core/network/api_client.dart';
import 'package:dashboard/core/network/api_constants.dart';
import 'package:dashboard/core/network/api_exception.dart';
import 'package:dashboard/core/storage/token_storage.dart';
import 'package:dashboard/features/auth/data/auth_repository.dart';
import 'package:dashboard/features/auth/data/user_model.dart';
import 'package:dio/dio.dart';

class ApiAuthRepository implements AuthRepository {
  final ApiClient _client;
  final TokenStorage _storage;

  ApiAuthRepository(this._client, this._storage);

  @override
  Future<UserModel> login(String login, String password) async {
    try {
      final res = await _client.dio.post(
        ApiConstants.login,
        data: {'login': login, 'password': password},
      );
      final data = res.data['data'] as Map<String, dynamic>;
      final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
      final token = data['token'] as String;

      // a borrower account must not enter the dashboard
      if (!user.isOwner) {
        await _revoke(token);
        throw const ApiException('This dashboard is for library owners only.');
      }

      await _storage.saveToken(token);
      return user;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  @override
  Future<UserModel?> restoreSession() async {
    final token = await _storage.readToken();
    if (token == null) return null;

    try {
      final res = await _client.dio.get(ApiConstants.user);
      final user = UserModel.fromJson(res.data as Map<String, dynamic>);
      if (!user.isOwner) {
        await _storage.clearToken();
        return null;
      }
      return user;
    } on DioException catch (e) {
      // token expired or deleted
      if (e.response?.statusCode == 401) {
        await _storage.clearToken();
        return null;
      }
      throw ApiException.fromDio(e);
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _client.dio.post(ApiConstants.logout);
    } catch (_) {
      // even if the server can not be reached, we still log out locally
    }
    await _storage.clearToken();
  }

  Future<void> _revoke(String token) async {
    try {
      await _client.dio.post(
        ApiConstants.logout,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
    } catch (_) {}
  }
}
