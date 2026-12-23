import 'package:dashboard/features/orders/data/order_item_model.dart';
import 'package:dashboard/features/orders/data/order_status.dart';

class OrderModel {
  final int id;
  final int userId;
  final OrderStatus status;
  final bool paymentStatus;
  final List<OrderItemModel> items;
  final DateTime createdAt;
  final customerName = 'User#1';
  final address = 'Damascus/Syria';

  OrderModel({
    required this.id,
    required this.userId,
    required this.status,
    required this.paymentStatus,
    required this.items,
    required this.createdAt,
  });

  String get costumerName => 'Costumer $userId';
  String get deliveryAddress => 'Damascus / Syria';

  int get itemsCount => items.fold(0, (sum, item) => sum + item.quantity);

  double get total =>
      items.fold(0.0, (sum, item) => sum + item.price * item.quantity);

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'],
      userId: json['user_id'],
      status: OrderStatus.fromApi(json['status']),
      items: (json['items'] as List<dynamic>)
          .map((item) => OrderItemModel.fromJson(item as Map<String, dynamic>))
          .toList(),
      createdAt: DateTime.parse(json['created_at']),
      paymentStatus: json['payment_status'] == 'paid' ? true : false,
    );
  }

  OrderModel copyWith({OrderStatus? status}) {
    return OrderModel(
      id: id,
      userId: userId,
      status: status ?? this.status,
      paymentStatus: paymentStatus,
      items: items,
      createdAt: createdAt,
    );
  }
}
