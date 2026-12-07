import 'package:dio/dio.dart';

import 'api_constants.dart';
import '../storage/token_storage.dart';

class ApiClient {
  final Dio dio;
  final TokenStorage tokenStorage;

  // The [tokenStorage] parameter is optional. If not provided, a new instance of [TokenStorage] will be created.
  ApiClient({TokenStorage? tokenStorage})
    : tokenStorage = tokenStorage ?? TokenStorage(),
      dio = Dio(
        BaseOptions(
          baseUrl: ApiConstants.baseUrl,
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
        ),
      ) {
    //if the user is logged in, add the token to the request header
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await this.tokenStorage.readToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          dio.interceptors.add(
            LogInterceptor(requestBody: true, responseBody: true),
          );
          return handler.next(options);
        },
      ),
    );
  }
}
