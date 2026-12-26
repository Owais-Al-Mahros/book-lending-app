import 'package:equatable/equatable.dart';
import 'package:mobile/features/orders/data/order_details_model.dart';

abstract class OrderDetailsState extends Equatable {
  const OrderDetailsState();

  @override
  List<Object> get props => [];
}

class OrderDetailsLoading extends OrderDetailsState {
  const OrderDetailsLoading();
}

class OrderDetailsSuccess extends OrderDetailsState {
  final OrderDetails order;
  const OrderDetailsSuccess(this.order);

  @override
  List<Object> get props => [order];
}

class OrderDetailsFailure extends OrderDetailsState {
  final String message;
  const OrderDetailsFailure(this.message);

  @override
  List<Object> get props => [message];
}
