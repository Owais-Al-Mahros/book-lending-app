import 'package:dashboard/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

class OrderInfoCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool? paymentStatus;
  const OrderInfoCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.paymentStatus,
  });

  @override
  @override
  Widget build(BuildContext context) {
    final paid = paymentStatus;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: AppColors.mist,
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.slate),
              const SizedBox(width: 4),
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.slate,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          paid != null
              ? _paymentBadge(paid)
              : Text(
                  value,
                  style: const TextStyle(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
        ],
      ),
    );
  }

  Widget _paymentBadge(bool paid) {
    final forGroundColor = paid ? AppColors.sentText : AppColors.preparingText;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: paid ? AppColors.teal : AppColors.pink,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            paid ? Icons.check : Icons.cancel_outlined,
            size: 14,
            color: forGroundColor,
          ),
          const SizedBox(width: 6),
          Text(
            value,
            style: TextStyle(
              color: forGroundColor,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
