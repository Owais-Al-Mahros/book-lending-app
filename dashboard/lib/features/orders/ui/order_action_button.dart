import 'package:dashboard/core/theme/app_colors.dart';
import 'package:dashboard/features/orders/bloc/orders_bloc.dart';
import 'package:dashboard/features/orders/bloc/orders_event.dart';
import 'package:dashboard/features/orders/data/order_model.dart';
import 'package:dashboard/features/orders/data/order_status.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class OrderActionButton extends StatelessWidget {
  final OrderModel order;
  final bool isUpdating;

  const OrderActionButton({
    super.key,
    required this.order,
    required this.isUpdating,
  });
  @override
  Widget build(BuildContext context) {
    final nextStatus = _nextStatus(order.status);
    if (nextStatus == null) return const Text('No Action');
    return FilledButton(
      style: FilledButton.styleFrom(backgroundColor: AppColors.slate),
      onPressed: isUpdating
          ? null
          : () => context.read<OrdersBloc>().add(
              OrderStatusUpdateRequested(order.id, nextStatus),
            ),
      child: isUpdating
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 15,
                  height: 15,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.mist,
                  ),
                ),
                SizedBox(width: 5),
                Text('Updating...'),
              ],
            )
          : Text('Mark as ${nextStatus.label.toLowerCase()}'),
    );
  }

  OrderStatus? _nextStatus(OrderStatus status) => switch (status) {
    OrderStatus.preparing => OrderStatus.sent,
    OrderStatus.sent => OrderStatus.received,
    _ => null,
  };
}
