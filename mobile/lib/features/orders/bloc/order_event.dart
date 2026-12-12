import 'package:equatable/equatable.dart';

abstract class OrdersEvent extends Equatable {
  const OrdersEvent();

  @override
  List<Object> get props => [];
}

class OrdersRequested extends OrdersEvent {
  const OrdersRequested();
}

class OrdersReset extends OrdersEvent {
  const OrdersReset();
}
