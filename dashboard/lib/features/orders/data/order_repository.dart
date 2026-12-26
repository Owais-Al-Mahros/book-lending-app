import 'package:dashboard/features/orders/data/order_model.dart';
import 'package:dashboard/features/orders/data/order_status.dart';

abstract class OrderRepository {
  Future<List<OrderModel>> getOrders();

  Future<OrderModel> updateStatus(int orderId, OrderStatus newStatus);

  Future<OrderModel> returnBooks(int orderId, int itemId, int quantity);
}
