import 'package:dashboard/features/orders/data/order_model.dart';
import 'package:dashboard/features/orders/data/order_status.dart';
import 'package:equatable/equatable.dart';

enum OrdersLoadStatus { initial, loading, success, failure }

class OrdersState extends Equatable {
  final OrdersLoadStatus loadStatus;
  final List<OrderModel> orders;
  final OrderStatus? filter;
  final int? updatingOrderId;
  final String? errorMessage;

  const OrdersState({
    this.loadStatus = OrdersLoadStatus.loading,
    this.orders = const [],
    this.filter,
    this.updatingOrderId,
    this.errorMessage,
  });

  List<OrderModel> get visibleOrders {
    if (filter == null) return orders;
    return orders.where((o) => o.status == filter).toList();
  }

  OrdersState copyWith({
    OrdersLoadStatus? loadStatus,
    List<OrderModel>? orders,
    OrderStatus? filter,
    bool clearFilter = false,
    int? updatingOrderId,
    bool clearUpdatingOrderId = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return OrdersState(
      loadStatus: loadStatus ?? this.loadStatus,
      orders: orders ?? this.orders,
      filter: clearFilter ? null : (filter ?? this.filter),
      updatingOrderId: clearUpdatingOrderId
          ? null
          : (updatingOrderId ?? this.updatingOrderId),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [loadStatus , orders , filter , updatingOrderId ,errorMessage];
}

