import 'package:dashboard/features/orders/data/order_status.dart';
import 'package:dashboard/features/orders/ui/orders_status_style.dart';
import 'package:flutter/widgets.dart';

class StatusBadge extends StatelessWidget {
  final OrderStatus status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: status.background,
      ),
      padding: EdgeInsets.symmetric(vertical: 5, horizontal: 12),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: status.foreground,
            ),
          ),
          SizedBox(width: 6),
          Text(
            status.label,
            style: TextStyle(
              color: status.foreground,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
