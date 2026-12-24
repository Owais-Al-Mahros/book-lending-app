import 'package:dashboard/features/orders/data/order_model.dart';
import 'package:flutter/material.dart';

class OrdersDetailsView extends StatelessWidget {
  final OrderModel order;
  final VoidCallback onBack;
  const OrdersDetailsView({
    super.key,
    required this.order,
    required this.onBack,
  });
  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      icon: Icon(Icons.arrow_back_ios),
      onPressed: onBack,
      label: Text('#${order.id}'),
    );
  }
}
