import 'package:flutter/material.dart';
import 'package:dashboard/core/theme/app_colors.dart';
import 'package:dashboard/core/utils/formatters.dart';
import 'package:dashboard/features/orders/data/order_model.dart';
import 'package:dashboard/features/orders/ui/order_action_button.dart';
import 'package:dashboard/features/orders/ui/status_badge.dart';

class OrdersTable extends StatelessWidget {
  final List<OrderModel> orders;
  final Set<int> updatingOrderIds;
  final ValueChanged<int> onOrderTap;
  const OrdersTable({
    super.key,
    required this.orders,
    required this.updatingOrderIds,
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
            DataCell(Text(o.customerName)),
            DataCell(Text(formatDate(o.createdAt))),
            DataCell(Text('${o.itemsCount}')),
            DataCell(Text('\$${o.total.toStringAsFixed(2)}')),
            DataCell(StatusBadge(status: o.status)),
            DataCell(
              OrderActionButton(
                order: o,
                isUpdating: updatingOrderIds.contains(o.id),
              ),
            ),
          ],
        );
      }).toList(),
    );
  }
}
