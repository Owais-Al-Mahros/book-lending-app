import 'package:dashboard/core/theme/app_colors.dart';
import 'package:dashboard/core/utils/formatters.dart';
import 'package:dashboard/features/orders/bloc/orders_bloc.dart';
import 'package:dashboard/features/orders/bloc/orders_event.dart';
import 'package:dashboard/features/orders/data/order_item_model.dart';
import 'package:dashboard/features/orders/data/order_status.dart';
import 'package:dashboard/features/orders/data/payment_status.dart';
import 'package:dashboard/features/orders/data/order_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class OrderItemsTable extends StatelessWidget {
  final OrderModel order;

  final bool isUpdating;

  const OrderItemsTable({
    super.key,
    required this.order,
    required this.isUpdating,
  });

  // the server accepts returns only for received and paid orders
  bool get _canReturn =>
      order.status == OrderStatus.received &&
      order.paymentStatus == PaymentStatus.paid;

  Future<void> _confirmReturn(
    BuildContext context,
    OrderItemModel item,
  ) async {
    final bloc = context.read<OrdersBloc>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Confirm return'),
        content: Text(
          'Did you receive ${item.remainingQuantity} x "${item.bookTitle}"? '
          'This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    bloc.add(OrderReturnRequested(order.id, item.id, item.remainingQuantity));
  }

  @override
  Widget build(BuildContext context) {
    return DataTable(
      headingRowColor: WidgetStatePropertyAll(AppColors.mist),
      headingTextStyle: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
      columns: [
        DataColumn(label: Text('Book')),
        DataColumn(label: Text('Quantity'), numeric: true),
        DataColumn(label: Text('Days'), numeric: true),
        DataColumn(label: Text('Price Per Copy')),
        DataColumn(label: Text('SubTotal'), numeric: true),
        DataColumn(label: Text('Returned')),
        DataColumn(label: Text('Return Date')),
        if (_canReturn) DataColumn(label: Text('Action')),
      ],
      rows: [
        ...order.items.map(
          (book) => DataRow(
            cells: [
              DataCell(Text(book.bookTitle)),
              DataCell(Text('${book.quantity}')),
              DataCell(Text('${book.borrowingDays}')),
              DataCell(Text('\$${book.price.toStringAsFixed(2)}')),
              DataCell(Text('\$${book.totalPrice.toStringAsFixed(2)}')),
              DataCell(Text('${book.returnedQuantity} / ${book.quantity}')),
              DataCell(
                Text(
                  book.returnDate == null ? '-' : formatDate(book.returnDate!),
                ),
              ),
              if (_canReturn)
                DataCell(
                  book.remainingQuantity == 0
                      ? const Text('Returned')
                      : OutlinedButton(
                          onPressed: isUpdating
                              ? null
                              : () => _confirmReturn(context, book),
                          child: const Text('Confirm return'),
                        ),
                ),
            ],
          ),
        ),
        DataRow(
          cells: [
            DataCell(
              Text('Total', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            DataCell.empty,
            DataCell.empty,
            DataCell.empty,
            DataCell(
              Text(
                '\$${order.total.toStringAsFixed(2)}',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataCell.empty,
            DataCell.empty,
            if (_canReturn) DataCell.empty,
          ],
        ),
      ],
    );
  }
}
