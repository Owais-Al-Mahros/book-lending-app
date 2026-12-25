import 'package:flutter/material.dart';
import 'package:mobile/features/pages/colors.dart';
import 'package:mobile/models/order.dart';
import 'package:intl/intl.dart';

class OrderCard extends StatelessWidget {
  final OrderModel order;
  final VoidCallback? onCancel; // null يعني ما في زر إلغاء
  final VoidCallback? onReturn; // null يعني ما في زر إرجاع
  final VoidCallback? onPay; // null يعني ما في زر دفع
  const OrderCard({
    super.key,
    required this.order,
    this.onPay,
    this.onCancel,
    this.onReturn,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: MyColors.color3,
        border: Border.all(color: MyColors.basicColor, width: 0.1),
        borderRadius: BorderRadius.all(Radius.circular(15)),
      ),
      padding: EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    'Order #${order.orderId} - ',
                    style: TextStyle(fontSize: 18),
                  ),
                  Text(
                    _formatDate(order.startDate),
                    style: TextStyle(color: MyColors.hintColor, fontSize: 12),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: order.status == OrderStatus.pending
                      ? MyColors.color1
                      : order.status == OrderStatus.shipped
                          ? MyColors.color2
                          : MyColors.basicColor,
                  borderRadius: BorderRadius.circular(20),
                  border: order.status == OrderStatus.shipped
                      ? Border.all(color: MyColors.color4)
                      : null,
                ),
                child: Text(
                  order.status.label,
                  style: TextStyle(
                    color: order.status == OrderStatus.shipped ||
                            order.status == OrderStatus.pending
                        ? Colors.black
                        : Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            order.bookName,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          Row(
            children: List.generate(3, (index) {
              return Expanded(
                child: Container(
                  margin: EdgeInsets.only(right: index == 2 ? 0 : 5),
                  height: 4,
                  decoration: BoxDecoration(
                    color: index < _getProgress(order)
                        ? MyColors.basicColor
                        : MyColors.color1,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              );
            }),
          ),
          SizedBox(height: 10),
          Row(
            children: [
              Text(
                order.isOverdue
                    ? 'Overdue : ${_formatDate(order.endDate)}'
                    : 'Return By : ${_formatDate(order.endDate)}',
                style: TextStyle(
                  color: order.isOverdue ? Colors.red : MyColors.hintColor,
                  fontSize: 12,
                ),
              ),
              const Spacer(),
              if (onPay != null)
                _actionButton('Pay now', MyColors.basicColor, onPay!),
              if (onCancel != null)
                _actionButton('Cancel order', Colors.red, onCancel!),
              if (onReturn != null)
                _actionButton('Return books', MyColors.basicColor, onReturn!),
            ],
          ),
        ],
      ),
    );
  }

  Widget _actionButton(String text, Color color, VoidCallback onTap) => InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      );
}

String _formatDate(DateTime? date) {
  if (date == null) return '—';
  return DateFormat('d MMM').format(date); // 1 Oct
}

int _getProgress(OrderModel order) {
  switch (order.status) {
    case OrderStatus.pending:
      return 1;

    case OrderStatus.shipped:
      return 2;

    case OrderStatus.received:
    case OrderStatus.returned:
      return 3;

    default:
      return 0;
  }
}
