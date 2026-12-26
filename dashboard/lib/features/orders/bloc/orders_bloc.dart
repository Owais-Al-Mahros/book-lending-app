
import 'package:dashboard/features/orders/bloc/orders_event.dart';
import 'package:dashboard/features/orders/bloc/orders_state.dart';
import 'package:dashboard/features/orders/data/order_model.dart';
import 'package:dashboard/features/orders/data/order_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class OrdersBloc extends Bloc<OrdersEvent, OrdersState> {
  final OrderRepository _repository;

  OrdersBloc(this._repository) : super(const OrdersState()) {
    on<OrdersLoadRequested>(_onLoadRequested);
    on<OrdersFilterChanged>(_onFilterChanged);
    on<OrderStatusUpdateRequested>(_onStatusUpdateRequested);
    on<OrderReturnRequested>(_onReturnRequested);
  }

  Future<void> _onLoadRequested(
    OrdersLoadRequested event,
    Emitter<OrdersState> emit,
  ) async {
    emit(
      state.copyWith(loadStatus: OrdersLoadStatus.loading, clearError: true),
    );
    try {
      final orders = await _repository.getOrders();
      emit(
        state.copyWith(loadStatus: OrdersLoadStatus.success, orders: orders),
      );
    } catch (e) {
      emit(
        state.copyWith(
          loadStatus: OrdersLoadStatus.failure,
          errorMessage: _message(e),
        ),
      );
    }
  }

  void _onFilterChanged(OrdersFilterChanged event, Emitter<OrdersState> emit) {
    emit(
      state.copyWith(filter: event.status, clearFilter: event.status == null),
    );
  }

  Future<void> _onStatusUpdateRequested(
    OrderStatusUpdateRequested event,
    Emitter<OrdersState> emit,
  ) => _update(
    event.orderId,
    emit,
    () => _repository.updateStatus(event.orderId, event.newStatus),
  );

  Future<void> _onReturnRequested(
    OrderReturnRequested event,
    Emitter<OrdersState> emit,
  ) => _update(
    event.orderId,
    emit,
    () => _repository.returnBooks(event.orderId, event.itemId, event.quantity),
  );

  // shared by every action that changes one order
  Future<void> _update(
    int orderId,
    Emitter<OrdersState> emit,
    Future<OrderModel> Function() action,
  ) async {
    // ignore a second click on an order that is already updating
    if (state.updatingOrderIds.contains(orderId)) return;

    emit(
      state.copyWith(
        updatingOrderIds: {...state.updatingOrderIds, orderId},
        clearError: true,
      ),
    );
    try {
      final updated = await action();
      final newList = state.orders
          .map((o) => o.id == updated.id ? updated : o)
          .toList();
      emit(
        state.copyWith(
          orders: newList,
          updatingOrderIds: _without(orderId),
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          errorMessage: _message(e),
          updatingOrderIds: _without(orderId),
        ),
      );
    }
  }

  // removes only this order, the others keep their loading indicator
  Set<int> _without(int orderId) =>
      {...state.updatingOrderIds}..remove(orderId);

  String _message(Object e) => e.toString().replaceFirst('Exception: ', '');
}
