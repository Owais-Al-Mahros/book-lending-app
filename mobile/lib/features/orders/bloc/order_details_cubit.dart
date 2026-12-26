import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/core/network/api_exception.dart';
import 'package:mobile/features/orders/bloc/order_details_state.dart';
import 'package:mobile/features/orders/data/order_details_repository.dart';

class OrderDetailsCubit extends Cubit<OrderDetailsState> {
  final OrderDetailsRepository _repository;
  OrderDetailsCubit(this._repository) : super(const OrderDetailsLoading());

  Future<void> load(int orderId) async {
    emit(const OrderDetailsLoading());
    try {
      final order = await _repository.getOrder(orderId);
      // المستخدم ممكن يكون طلع من الصفحة قبل ما يوصل الرد
      if (!isClosed) emit(OrderDetailsSuccess(order));
    } on ApiException catch (e) {
      if (!isClosed) emit(OrderDetailsFailure(e.message));
    } catch (_) {
      if (!isClosed) {
        emit(
          const OrderDetailsFailure(
            'Unexpected error occurred. Please try again.',
          ),
        );
      }
    }
  }
}
