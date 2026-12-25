import 'package:dio/dio.dart';
import 'package:mobile/core/network/api_client.dart';
import 'package:mobile/core/network/api_exception.dart';
import 'package:mobile/models/order.dart';

abstract class OrderRepository {
  Future<List<OrderModel>> getOrders();
  Future<void> cancelOrder(int orderId);
  Future<void> returnOrder(OrderModel order);
}

class ApiOrderRepository implements OrderRepository {
  final ApiClient _client;
  ApiOrderRepository(this._client);

  @override
  Future<List<OrderModel>> getOrders() async {
    try {
      final orders = <OrderModel>[];
      int page = 1;
      int lastPage = 1;

      // الباك إند بيبعت الطلبات على صفحات، منجيبهن كلهن
      while (page <= lastPage) {
        final response = await _client.dio.get(
          '/orders',
          queryParameters: {'per_page': 50, 'page': page},
        );
        final data = response.data['data'];
        for (final order in data['orders']) {
          orders.add(OrderModel.fromJSON(order));
        }
        lastPage = data['meta']['last_page'];
        page++;
      }
      return orders;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  @override
  Future<void> cancelOrder(int orderId) async {
    try {
      await _client.dio.patch(
        '/orders/$orderId/cancel',
        data: {'cancellation_reason': 'Cancelled by the borrower'},
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// بيرجّع كل الكتب اللي لسا ما رجعت بالطلب.
  @override
  Future<void> returnOrder(OrderModel order) async {
    try {
      for (final item in order.remainingItems.entries) {
        // الباك إند بيقبل 5 نسخ بالمرة كحد أقصى
        int left = item.value;
        while (left > 0) {
          final quantity = left > 5 ? 5 : left;
          await _client.dio.patch(
            '/orders/${order.orderId}/items/${item.key}/return',
            data: {'quantity': quantity},
          );
          left -= quantity;
        }
      }
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}

class MockOrderRepository implements OrderRepository {
  final bool simulateFailure;
  const MockOrderRepository({this.simulateFailure = false});

  @override
  Future<void> cancelOrder(int orderId) async {}

  @override
  Future<void> returnOrder(OrderModel order) async {}

  @override
  Future<List<OrderModel>> getOrders() async {
    await Future.delayed(const Duration(seconds: 1));

    if (simulateFailure) {
      throw const ApiException('Unable To Connect To The Server!');
    }

    return [
      OrderModel(
        orderId: 20,
        bookName: 'Clean Code',
        status: OrderStatus.pending,
        startDate: DateTime(2026, 10, 1),
        endDate: DateTime(2026, 10, 10),
      ),
      OrderModel(
        orderId: 21,
        bookName: 'The Pragmatic Programmer',
        status: OrderStatus.shipped,
        startDate: DateTime(2026, 10, 3),
        endDate: DateTime(2026, 10, 17),
      ),
      OrderModel(
        orderId: 22,
        bookName: 'Design Patterns',
        status: OrderStatus.received,
        startDate: DateTime(2026, 9, 20),
        endDate: DateTime(2026, 10, 4),
      ),
      OrderModel(
        orderId: 23,
        bookName: 'Refactoring',
        status: OrderStatus.pending,
        startDate: null,
        endDate: null,
      ),
    ];
  }
}
