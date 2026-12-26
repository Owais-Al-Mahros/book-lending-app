import 'package:dashboard/core/theme/app_colors.dart';
import 'package:dashboard/core/utils/formatters.dart';
import 'package:dashboard/features/orders/data/order_model.dart';
import 'package:dashboard/features/orders/data/payment_status.dart';
import 'package:dashboard/features/orders/ui/details/order_info_card.dart';
import 'package:dashboard/features/orders/ui/details/order_items_table.dart';
import 'package:dashboard/features/orders/ui/details/order_progress_stepper.dart';
import 'package:dashboard/features/orders/ui/order_action_button.dart';
import 'package:dashboard/features/orders/ui/status_badge.dart';
import 'package:flutter/material.dart';

class OrdersDetailsView extends StatelessWidget {
  final OrderModel order;
  final VoidCallback onBack;
  final bool isUpdating;

  const OrdersDetailsView({
    super.key,
    required this.order,
    required this.onBack,
    required this.isUpdating,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextButton.icon(
            icon: const Icon(Icons.arrow_back, color: AppColors.ink),
            onPressed: onBack,
            label: const Text(
              'Back To Orders',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.ink,
              ),
            ),
          ),
          Row(
            children: [
              Text(
                'Order #${order.id}',
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 10),
              StatusBadge(status: order.status),
              const Spacer(),
              OrderActionButton(order: order, isUpdating: isUpdating),
            ],
          ),
          const SizedBox(height: 20),
          OrderProgressStepper(
            status: order.status,
            cancellationReason: order.cancellationReason,
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: OrderInfoCard(
                  icon: Icons.person,
                  label: 'Customer',
                  value: order.customerName,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: OrderInfoCard(
                  icon: Icons.location_on_outlined,
                  label: 'Address',
                  value: order.deliveryAddress,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: OrderInfoCard(
                  icon: Icons.date_range_outlined,
                  label: 'Placed On',
                  value: formatDate(order.createdAt),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: OrderInfoCard(
                  icon: Icons.payment,
                  label: 'Payment',
                  value: order.paymentStatus.label,
                  paymentStatus: order.paymentStatus == PaymentStatus.paid,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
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
                child: OrderItemsTable(order: order, isUpdating: isUpdating),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
