import 'package:dashboard/core/theme/app_colors.dart';
import 'package:dashboard/features/orders/data/order_status.dart';
import 'package:dashboard/features/orders/ui/status_badge.dart';
import 'package:flutter/material.dart';

class OrdersByStatusCard extends StatelessWidget {
  final Map<OrderStatus, int> orderStatus;

  const OrdersByStatusCard({super.key, required this.orderStatus});

  @override
  Widget build(BuildContext context) {
    final statuses = [
      OrderStatus.preparing,
      OrderStatus.sent,
      OrderStatus.received,
      OrderStatus.returned,
      OrderStatus.cancelled,
    ];

    final rows = <Widget>[];
    for (final status in statuses) {
      final count = orderStatus[status] ?? 0;
      rows.add(_statusRow(status, count));
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.mist,
        border: Border.all(color: AppColors.sand),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Orders by status',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 12),
          ...rows,
        ],
      ),
    );
  }

  Widget _statusRow(OrderStatus status, int count) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          StatusBadge(status: status),
          const Spacer(),
          Text(
            '$count',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
