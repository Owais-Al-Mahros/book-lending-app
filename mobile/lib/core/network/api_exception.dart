import 'package:dio/dio.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  factory ApiException.fromDio(DioException e) {
    // backend is slow or not available
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      return const ApiException('The Connection timed Out; Please Try Again!');
    }

    // no connection (no internet / server off / wrong IP)
    if (e.type == DioExceptionType.connectionError) {
      return const ApiException('Unable To Connect To The Server!');
    }

    final code = e.response?.statusCode;
    final data = e.response?.data;

    if (data is Map) {
      // validation errors (422): { data: { errors: { field: [msg, ...] } } }
      final inner = data['data'];
      final errors = inner is Map ? inner['errors'] : null;
      if (errors is Map && errors.isNotEmpty) {
        final first = errors.values.first;
        if (first is List && first.isNotEmpty) {
          return ApiException(first.first.toString(), statusCode: code);
        }
      }

      // the server sent its own message (like 401)
      if (data['message'] is String) {
        return ApiException(data['message'] as String, statusCode: code);
      }
    }
    return ApiException(_messageByStatus(code), statusCode: code);
  }

  static String _messageByStatus(int? code) {
    switch (code) {
      case 401:
        return 'Your session has expired, please log in again.';
      case 403:
        return 'You do not have permission to do this.';
      case 404:
        return 'The requested item was not found.';
      case 422:
        return 'The submitted data is invalid.';
      default:
        if ((code ?? 0) >= 500) return 'Server error, please try later.';
        return 'An Unexpected Error Occurred!';
    }
  }

  @override
  String toString() => message;
}
