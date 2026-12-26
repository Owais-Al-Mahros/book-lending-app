import 'package:dashboard/features/orders/data/order_item_model.dart';
import 'package:dashboard/features/orders/data/order_status.dart';
import 'package:dashboard/features/orders/data/payment_status.dart';

class OrderModel {
  final int id;
  final int userId;
  final OrderStatus status;
  final PaymentStatus paymentStatus;
  final String customerName;
  final String? customerPhone;
  final String deliveryAddress;
  final String? cancellationReason;
  final List<OrderItemModel> items;
  final DateTime createdAt;

  const OrderModel({
    required this.id,
    required this.userId,
    required this.status,
    required this.paymentStatus,
    required this.customerName,
    this.customerPhone,
    required this.deliveryAddress,
    this.cancellationReason,
    required this.items,
    required this.createdAt,
  });

  int get itemsCount => items.fold(0, (sum, item) => sum + item.quantity);

  double get total =>
      items.fold(0.0, (sum, item) => sum + item.price * item.quantity);

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    // "borrower" is only sent to owners: { name, phone }
    final borrower = json['borrower'];
    final borrowerName = borrower is Map ? borrower['name'] as String? : null;
    final borrowerPhone = borrower is Map ? borrower['phone'] as String? : null;
    final rawItems = (json['items'] as List<dynamic>?) ?? [];

    return OrderModel(
      id: json['id'] as int,
      userId: json['user_id'] as int,
      status: OrderStatus.fromApi(json['status'] as String?),
      paymentStatus: PaymentStatus.fromApi(json['payment_status'] as String?),
      customerName: borrowerName ?? 'Customer #${json['user_id']}',
      customerPhone: borrowerPhone,
      deliveryAddress: (json['delivery_address'] as String?) ?? '-',
      cancellationReason: json['cancellation_reason'] as String?,
      items: rawItems
          .map((item) => OrderItemModel.fromJson(item as Map<String, dynamic>))
          .toList(),
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  OrderModel copyWith({OrderStatus? status, List<OrderItemModel>? items}) {
    return OrderModel(
      id: id,
      userId: userId,
      status: status ?? this.status,
      paymentStatus: paymentStatus,
      customerName: customerName,
      customerPhone: customerPhone,
      deliveryAddress: deliveryAddress,
      cancellationReason: cancellationReason,
      items: items ?? this.items,
      createdAt: createdAt,
    );
  }
}
