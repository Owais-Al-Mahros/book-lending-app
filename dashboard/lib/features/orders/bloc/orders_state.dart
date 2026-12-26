import 'package:dashboard/features/orders/data/order_model.dart';
import 'package:dashboard/features/orders/data/order_status.dart';
import 'package:equatable/equatable.dart';

enum OrdersLoadStatus { initial, loading, success, failure }

class OrdersState extends Equatable {
  final OrdersLoadStatus loadStatus;
  final List<OrderModel> orders;
  final OrderStatus? filter;
  // ids of the orders that are being updated right now
  final Set<int> updatingOrderIds;
  final String? errorMessage;

  const OrdersState({
    this.loadStatus = OrdersLoadStatus.loading,
    this.orders = const [],
    this.filter,
    this.updatingOrderIds = const {},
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
    Set<int>? updatingOrderIds,
    String? errorMessage,
    bool clearError = false,
  }) {
    return OrdersState(
      loadStatus: loadStatus ?? this.loadStatus,
      orders: orders ?? this.orders,
      filter: clearFilter ? null : (filter ?? this.filter),
      updatingOrderIds: updatingOrderIds ?? this.updatingOrderIds,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [loadStatus , orders , filter , updatingOrderIds ,errorMessage];
}

