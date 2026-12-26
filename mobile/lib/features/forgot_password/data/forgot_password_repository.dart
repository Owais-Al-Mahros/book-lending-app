import 'package:dio/dio.dart';
import 'package:mobile/core/network/api_client.dart';
import 'package:mobile/core/network/api_constants.dart';
import 'package:mobile/core/network/api_exception.dart';

class ForgotPasswordRepository {
  final ApiClient _client;

  ForgotPasswordRepository(this._client);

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
