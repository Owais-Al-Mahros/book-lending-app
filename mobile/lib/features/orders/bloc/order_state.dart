import 'package:equatable/equatable.dart';
import 'package:mobile/models/order.dart';

abstract class OrderState extends Equatable {
  const OrderState();

  @override
  List<Object> get props => [];
}

class OrdersLoading extends OrderState {
  const OrdersLoading();
}

class OrdersSuccess extends OrderState {
  final List<OrderModel> orders;
  const OrdersSuccess(this.orders);

  @override
  List<Object> get props => [orders];
}

class OrdersFailure extends OrderState {
  final String message;
  const OrdersFailure(this.message);

  @override
  List<Object> get props => [message];
}
