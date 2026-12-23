
import 'package:dashboard/features/orders/bloc/orders_event.dart';
import 'package:dashboard/features/orders/bloc/orders_state.dart';
import 'package:dashboard/features/orders/data/order_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class OrdersBloc extends Bloc<OrdersEvent, OrdersState> {
  final OrderRepository _repository;

  OrdersBloc(this._repository) : super(const OrdersState()) {
    on<OrdersLoadRequested>(_onLoadRequested);
    on<OrdersFilterChanged>(_onFilterChanged);
    on<OrderStatusUpdateRequested>(_onStatusUpdateRequested);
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
  ) async {
    emit(state.copyWith(updatingOrderId: event.orderId, clearError: true));
    try {
      final updated = await _repository.updateStatus(
        event.orderId,
        event.newStatus,
      );
      final newList = state.orders
          .map((o) => o.id == updated.id ? updated : o)
          .toList();
      emit(state.copyWith(orders: newList, clearUpdatingOrderId: true));
    } catch (e) {
      emit(
        state.copyWith(errorMessage: _message(e), clearUpdatingOrderId: true),
      );
    }
  }

  String _message(Object e) => e.toString().replaceFirst('Exception: ', '');
}
