import 'package:flutter/material.dart';
import 'package:dashboard/core/theme/app_colors.dart';
import 'package:dashboard/features/orders/data/order_status.dart';

extension OrdersStatusStyle on OrderStatus {
  Color get background => switch (this) {
    OrderStatus.pendingPayment => AppColors.sand,
    OrderStatus.preparing => AppColors.pink,
    OrderStatus.sent => AppColors.teal,
    OrderStatus.received => AppColors.slate,
    OrderStatus.returned => AppColors.aqua,
    OrderStatus.cancelled => AppColors.sand,
    OrderStatus.unknown => AppColors.sand,
  };

  Color get foreground => switch (this) {
    OrderStatus.pendingPayment => AppColors.cancelledText,
    OrderStatus.preparing => AppColors.preparingText,
    OrderStatus.sent => AppColors.sentText,
    OrderStatus.received => AppColors.mist,
    OrderStatus.returned => AppColors.sentText,
    OrderStatus.cancelled => AppColors.cancelledText,
    OrderStatus.unknown => AppColors.cancelledText,
  };
}
