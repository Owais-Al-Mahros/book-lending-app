import 'package:dashboard/core/theme/app_colors.dart';
import 'package:dashboard/core/widgets/error_view.dart';
import 'package:dashboard/features/orders/bloc/orders_bloc.dart';
import 'package:dashboard/features/orders/bloc/orders_event.dart';
import 'package:dashboard/features/orders/bloc/orders_state.dart';
import 'package:dashboard/features/orders/ui/orders_filter_bar.dart';
import 'package:dashboard/features/orders/ui/orders_table.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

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
              final isEmpty = state.visibleOrders.isEmpty;
              return Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Orders',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Paid orders from your borrowers, newest first',
                            ),
                          ],
                        ),
                        OutlinedButton.icon(
                          onPressed: () => context.read<OrdersBloc>().add(
                            const OrdersLoadRequested(),
                          ),
                          icon: const Icon(Icons.refresh, size: 16),
                          label: const Text('Refresh'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const OrdersFilterBar(),
                    const SizedBox(height: 16),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Container(
                          clipBehavior: Clip.antiAlias,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.mist),
                          ),
                          child: isEmpty
                              ? const Center(child: Text('No orders found.'))
                              : OrdersTable(
                                  orders: state.visibleOrders,
                                  updatingOrderId: state.updatingOrderId,
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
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
