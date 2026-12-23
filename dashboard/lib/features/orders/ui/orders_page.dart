import 'package:dashboard/core/widgets/error_view.dart';
import 'package:dashboard/features/orders/bloc/orders_bloc.dart';
import 'package:dashboard/features/orders/bloc/orders_event.dart';
import 'package:dashboard/features/orders/bloc/orders_state.dart';
import 'package:dashboard/features/orders/ui/orders_filter_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OrdersBloc, OrdersState>(
      builder: (context, state) {
        switch (state.loadStatus) {
          case OrdersLoadStatus.initial:
          case OrdersLoadStatus.loading:
            return Center(child: CircularProgressIndicator());
          case OrdersLoadStatus.success:
            if (state.orders.isEmpty) {
              return const Center(
                child: Text(
                  'No orders yet!',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
              );
            } else {
              return Column(
                children: [
                  const OrdersFilterBar(),
                  Text('${state.visibleOrders.length} order'),
                ],
              );
            }
          case OrdersLoadStatus.failure:
            return ErrorView(
              message: state.errorMessage ?? 'Something went wrong!',
              onRetry: () =>
                  context.read<OrdersBloc>().add(const OrdersLoadRequested()),
            );
        }
      },
    );
  }
}
