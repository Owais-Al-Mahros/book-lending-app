import 'package:dio/dio.dart';
import 'package:mobile/core/network/api_client.dart';
import 'package:mobile/core/network/api_exception.dart';
import 'package:mobile/features/orders/data/order_details_model.dart';

class OrderDetailsRepository {
  final ApiClient _client;
  OrderDetailsRepository(this._client);

  Future<OrderDetails> getOrder(int orderId) async {
    try {
      final response = await _client.dio.get('/orders/$orderId');
      return OrderDetails.fromJson(
        response.data['data'] as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
