import 'package:dashboard/core/theme/app_colors.dart';
import 'package:dashboard/core/utils/formatters.dart';
import 'package:dashboard/features/orders/bloc/orders_bloc.dart';
import 'package:dashboard/features/orders/bloc/orders_event.dart';
import 'package:dashboard/features/orders/data/order_model.dart';
import 'package:dashboard/features/orders/data/order_status.dart';
import 'package:dashboard/features/orders/ui/status_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class OrdersTable extends StatelessWidget {
  final List<OrderModel> orders;
  final int? updatingOrderId;
  final ValueChanged<int> onOrderTap;
  const OrdersTable({
    super.key,
    required this.orders,
    required this.updatingOrderId,
    required this.onOrderTap,
  });

  @override
  Widget build(BuildContext context) {
    return DataTable(
      headingRowColor: WidgetStatePropertyAll(AppColors.mist),
      headingTextStyle: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
      columns: const [
        DataColumn(label: Text('Order')),
        DataColumn(label: Text('Customer')),
        DataColumn(label: Text('Date')),
        DataColumn(label: Text('Books'), numeric: true),
        DataColumn(label: Text('Total'), numeric: true),
        DataColumn(label: Text('Status')),
        DataColumn(label: Text('Action')),
      ],
      rows: orders.map((o) {
        return DataRow(
          cells: [
            DataCell(
              Text(
                '#${o.id}',
                style: TextStyle(
                  decoration: TextDecoration.underline,
                  fontWeight: FontWeight.w700,
                ),
              ),
              onTap: () => onOrderTap(o.id),
            ),
            DataCell(Text(o.costumerName)),
            DataCell(Text(formatDate(o.createdAt))),
            DataCell(Text('${o.itemsCount}')),
            DataCell(Text('\$${o.total.toStringAsFixed(2)}')),
            DataCell(StatusBadge(status: o.status)),
            DataCell(_cellAction(context, o)),
          ],
        );
      }).toList(),
    );
  }

  OrderStatus? _nextStatus(OrderStatus status) => switch (status) {
    OrderStatus.preparing => OrderStatus.sent,
    OrderStatus.sent => OrderStatus.received,
    _ => null,
  };

  Widget _cellAction(BuildContext context, OrderModel order) {
    final nextStatus = _nextStatus(order.status);
    final isLoading = order.id == updatingOrderId;
    if (nextStatus == null) return Text('No Action');
    return FilledButton(
      style: FilledButton.styleFrom(backgroundColor: AppColors.slate),
      onPressed: isLoading
          ? null
          : () => context.read<OrdersBloc>().add(
              OrderStatusUpdateRequested(order.id, nextStatus),
            ),
      child: isLoading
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
}
