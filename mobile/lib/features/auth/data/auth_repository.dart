import 'package:dio/dio.dart';
import 'package:mobile/core/network/api_client.dart';
import 'package:mobile/core/network/api_constants.dart';
import 'package:mobile/core/network/api_exception.dart';
import 'package:mobile/models/user.dart';

import 'auth_response.dart';

class AuthRepository {
  final ApiClient _client;

  AuthRepository(this._client);

  Future<AuthResponse> login({
    required String identifier,
    required String password,
  }) {
    return _authenticate(ApiConstants.login, {
      'login': identifier.trim(),
      'password': password,
    });
  }

  bool _hasValue(String? v) => v != null && v.trim().isNotEmpty;

  Future<AuthResponse> register({
    required String name,
    String? phone,
    String? email,
    required String password,
  }) {
    return _authenticate(ApiConstants.register, {
      "name": name,
      'password': password,
      if (_hasValue(email)) 'email': email,
      if (_hasValue(phone)) 'phone': phone,
    });
  }

  Future<AuthResponse> _authenticate(
    String path,
    Map<String, dynamic> body,
  ) async {
    try {
      final response = await _client.dio.post(path, data: body);
      final data = response.data['data'] as Map<String, dynamic>;
      final token = data['token'] as String;
      //save token in every success login
      await _client.tokenStorage.saveToken(token);

      return AuthResponse(
        user: User.fromJSON(data['user'] as Map<String, dynamic>),
        token: token,
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<void> logout() async {
    try {
      await _client.dio.post(ApiConstants.logout);
    } on DioException catch (_) {
      // ignore error, we will clear the token anyway
    }
    await _client.tokenStorage.clearToken();
  }

  Future<bool> hasToken() async {
    final token = await _client.tokenStorage.readToken();
    return token != null;
  }

  Future<User> getCurrentUser() async {
    try {
      final response = await _client.dio.get(ApiConstants.user);
      return User.fromJSON(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<void> cleanToken() async {
    await _client.tokenStorage.clearToken();
  }
  
  Future<void> forgotPassword({required String email}) async {
    try {
      await _client.dio.post(
        ApiConstants.forgotPassword,
        data: {'email': email.trim()},
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<void> resetPassword({
    required String email,
    required String code,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      await _client.dio.post(
        ApiConstants.resetPassword,
        data: {
          'email': email.trim(),
          'code': code.trim(),
          'password': password,
          'password_confirmation': passwordConfirmation,
        },
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
