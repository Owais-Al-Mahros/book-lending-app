import 'package:dashboard/features/orders/data/order_status.dart';
import 'package:equatable/equatable.dart';

abstract class OrdersEvent extends Equatable {
  const OrdersEvent();

  @override
  List<Object?> get props => [];
}

class OrdersLoadRequested extends OrdersEvent {
  const OrdersLoadRequested();
}

class OrdersFilterChanged extends OrdersEvent {
  //all orders => null
  final OrderStatus? status;
  const OrdersFilterChanged(this.status);

  @override
  List<Object?> get props => [status];
}

class OrderReturnRequested extends OrdersEvent {
  final int orderId;
  final int itemId;
  final int quantity;

  const OrderReturnRequested(this.orderId, this.itemId, this.quantity);

  @override
  List<Object> get props => [orderId, itemId, quantity];
}

class OrderStatusUpdateRequested extends OrdersEvent {
  final int orderId;
  final OrderStatus newStatus;

  const OrderStatusUpdateRequested(this.orderId, this.newStatus);

  @override
  List<Object> get props => [orderId, newStatus];
}
