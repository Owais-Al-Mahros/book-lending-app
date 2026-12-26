import 'package:dashboard/core/theme/app_colors.dart';
import 'package:dashboard/core/utils/formatters.dart';
import 'package:dashboard/features/orders/data/order_model.dart';
import 'package:flutter/material.dart';

class OrderItemsTable extends StatelessWidget {
  final OrderModel order;

  const OrderItemsTable({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return DataTable(
      headingRowColor: WidgetStatePropertyAll(AppColors.mist),
      headingTextStyle: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
      columns: const [
        DataColumn(label: Text('Book')),
        DataColumn(label: Text('Quantity'), numeric: true),
        DataColumn(label: Text('Days'), numeric: true),
        DataColumn(label: Text('Price Per Copy')),
        DataColumn(label: Text('SubTotal'), numeric: true),
        DataColumn(label: Text('Returned')),
        DataColumn(label: Text('Return Date')),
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
          ],
        ),
      ],
    );
  }
}
