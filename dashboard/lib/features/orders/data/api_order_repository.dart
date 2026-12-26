import 'package:dashboard/core/network/api_client.dart';
import 'package:dashboard/core/network/api_constants.dart';
import 'package:dashboard/core/network/api_exception.dart';
import 'package:dashboard/features/orders/data/order_model.dart';
import 'package:dashboard/features/orders/data/order_repository.dart';
import 'package:dashboard/features/orders/data/order_status.dart';
import 'package:dio/dio.dart';

class ApiOrderRepository implements OrderRepository {
  final ApiClient _client;

  ApiOrderRepository(this._client);

  // the server gives at most 50 orders per page
  static const _perPage = 50;

  @override
  Future<List<OrderModel>> getOrders() async {
    try {
      final orders = <OrderModel>[];
      var page = 1;
      var lastPage = 1;

      // read all the pages
      do {
        final res = await _client.dio.get(
          ApiConstants.orders,
          queryParameters: {'page': page, 'per_page': _perPage},
        );
        final data = res.data['data'] as Map<String, dynamic>;
        final list = data['orders'] as List<dynamic>;
        for (final item in list) {
          orders.add(OrderModel.fromJson(item as Map<String, dynamic>));
        }
        lastPage = data['meta']['last_page'] as int;
        page++;
      } while (page <= lastPage);

      return orders;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  @override
  Future<OrderModel> updateStatus(int orderId, OrderStatus newStatus) async {
    try {
      final res = await _client.dio.patch(
        '${ApiConstants.orders}/$orderId/status',
        data: {'status': newStatus.apiValue},
      );
      return OrderModel.fromJson(res.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  @override
  Future<OrderModel> returnBooks(int orderId, int itemId, int quantity) async {
    try {
      final res = await _client.dio.patch(
        '${ApiConstants.orders}/$orderId/items/$itemId/return',
        data: {'quantity': quantity},
      );
      return OrderModel.fromJson(res.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
