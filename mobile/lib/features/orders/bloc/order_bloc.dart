import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/core/network/api_exception.dart';
import 'package:mobile/features/orders/data/order_repository.dart';

import 'package:mobile/features/orders/bloc/order_event.dart';
import 'package:mobile/features/orders/bloc/order_state.dart';

class OrdersBloc extends Bloc<OrdersEvent, OrderState> {
  final OrderRepository _repository;
  OrdersBloc(this._repository) : super(const OrdersLoading()) {
    on<OrdersRequested>(_OnOrdersRequested);
    on<OrdersReset>((event , emit) => emit(const OrdersLoading()));
  }

  Future<void> _OnOrdersRequested(
    OrdersRequested event,
    Emitter<OrderState> emit,
  ) async {
    emit(const OrdersLoading());
    try {
      final orders = await _repository.getOrders();
      emit(OrdersSuccess(orders));
    } on ApiException catch (e) {
      emit(OrdersFailure(e.message));
    } catch (_) {
      emit(const OrdersFailure('Unexpected error occurred. Please try again.'));
    }
  }
}
