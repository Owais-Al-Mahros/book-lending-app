import 'order_model.dart';
import 'order_status.dart';

abstract class OrderRepository {
  Future<List<OrderModel>> getOrders();

  Future<OrderModel> updateStatus(int orderId, OrderStatus newStatus);

  
 
}
