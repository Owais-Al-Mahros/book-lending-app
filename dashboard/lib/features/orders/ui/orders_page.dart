import 'package:dashboard/core/widgets/error_view.dart';
import 'package:dashboard/features/orders/bloc/orders_bloc.dart';
import 'package:dashboard/features/orders/bloc/orders_event.dart';
import 'package:dashboard/features/orders/bloc/orders_state.dart';
import 'package:dashboard/features/orders/ui/details/orders_details_view.dart';
import 'package:dashboard/features/orders/ui/orders_list_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  int? _selectedOrderId;

  @override
  Widget build(BuildContext context) {
    return BlocListener<OrdersBloc, OrdersState>(
      listenWhen: (previous, current) =>
          previous.errorMessage != current.errorMessage &&
          current.errorMessage != null &&
          current.loadStatus == OrdersLoadStatus.success,
      listener: (context, state) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(state.errorMessage!)));
      },
      child: BlocBuilder<OrdersBloc, OrdersState>(
        builder: (context, state) {
          switch (state.loadStatus) {
            case OrdersLoadStatus.initial:
            case OrdersLoadStatus.loading:
              return const Center(child: CircularProgressIndicator());
            case OrdersLoadStatus.success:
              final id = _selectedOrderId;
              final order = id == null
                  ? null
                  : state.orders.where((o) => o.id == id).firstOrNull;
              if (order == null) {
                return OrdersListView(
                  state: state,
                  onOrderTap: (id) => setState(() => _selectedOrderId = id),
                );
              } else {
                return OrdersDetailsView(
                  order: order,
                  onBack: () => setState(() => _selectedOrderId = null),
                  isUpdating: state.updatingOrderIds.contains(order.id),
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
      ),
    );
  }
}
