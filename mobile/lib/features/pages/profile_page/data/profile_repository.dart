import 'package:dio/dio.dart';
import 'package:mobile/core/network/api_client.dart';
import 'package:mobile/core/network/api_constants.dart';
import 'package:mobile/core/network/api_exception.dart';
import 'package:mobile/models/user.dart';

class ProfileRepository {
  final ApiClient _client;

  ProfileRepository(this._client);

  Future<User> addEmail(String email) async {
    try {
      final response = await _client.dio.patch(
        ApiConstants.addEmail,
        data: {'email': email},
      );
      final data = response.data['data'] as Map<String, dynamic>;
      // use the exact name your User model has (fromJson / fromJSON)
      return User.fromJSON(data['user'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  // The server sends validation errors like:
  // { data: { errors: { email: ["The email has already been taken."] } } }
  // ApiException.fromDio only reads the general "message",
  // so we look for the email message first.
  ApiException _mapError(DioException e) {
    final body = e.response?.data;
    final inner = body is Map ? body['data'] : null;
    final errors = inner is Map ? inner['errors'] : null;
    final emailError = errors is Map ? errors['email'] : null;

    if (emailError is List && emailError.isNotEmpty) {
      return ApiException(
        emailError.first.toString(),
        statusCode: e.response?.statusCode,
      );
    }

    // everything else (timeout, no connection, 401 ...)
    return ApiException.fromDio(e);
  }
}
