import 'package:mobile/core/network/api_exception.dart';
import 'package:mobile/models/order.dart';

abstract class OrderRepository {
  Future<List<OrderModel>> getOrders();
}

class MockOrderRepository implements OrderRepository {
  final bool simulateFailure;
  const MockOrderRepository({this.simulateFailure = false});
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
