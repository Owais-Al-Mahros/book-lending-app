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
    required String phone,
    required String password,
  }) {
    return _authenticate(ApiConstants.login, {
      'login': phone,
      'password': password,
    });
  }

  Future<AuthResponse> register({
    required String name,
    required String phone,
    required String password,
  }) {
    return _authenticate(ApiConstants.register, {
      "name": name,
      'phone': phone,
      'password': password,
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
        user: User.fromJson(data['user'] as Map<String, dynamic>),
        token: token,
      );
    } on DioException catch (e) {
      throw _mapError(e);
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

  //backend is slowly or not available
  ApiException _mapError(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      return const ApiException('The Connection timed Out; Please Try Again!');
    }

    //no connection (no internet / server off / wrong IP)
    if (e.type == DioExceptionType.connectionError) {
      return const ApiException('Unable To Connect To The Server!');
    }

    //error (like 401, 422)
    final data = e.response?.data;
    if (data is Map && data['message'] is String) {
      return ApiException(
        data['message'] as String,
        statusCode: e.response?.statusCode,
      );
    }

    return ApiException(
      'An Unexpected Error Occurred!',
      statusCode: e.response?.statusCode,
    );
  }

  Future<bool> hasToken() async {
    final token = await _client.tokenStorage.readToken();
    return token != null;
  }

  Future<User> getCurrentUser() async {
    try {
      final response = await _client.dio.get(ApiConstants.user);
      return User.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<void> cleanToken() async {
    await _client.tokenStorage.clearToken();
  }
}
