import 'package:dashboard/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:dashboard/features/orders/bloc/orders_bloc.dart';
import 'package:dashboard/features/orders/bloc/orders_event.dart';
import 'package:dashboard/features/orders/bloc/orders_state.dart';
import 'package:dashboard/features/orders/data/order_status.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class OrdersFilterBar extends StatelessWidget {
  const OrdersFilterBar({super.key});

  static const _options = <(String, OrderStatus?)>[
    ('All', null),
    ('Preparing', OrderStatus.preparing),
    ('Sent', OrderStatus.sent),
    ('Received', OrderStatus.received),
    ('Returned', OrderStatus.returned),
    ('Cancelled', OrderStatus.cancelled),
  ];

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OrdersBloc, OrdersState>(
      builder: (context, state) {
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final (label, status) in _options)
              ChoiceChip(
                label: Text('$label  ${_count(state, status)}'),
                selected: state.filter == status,
                onSelected: (_) =>
                    context.read<OrdersBloc>().add(OrdersFilterChanged(status)),
                selectedColor: AppColors.slate,
                backgroundColor: Colors.white,
                labelStyle: TextStyle(
                  color: state.filter == status ? Colors.white : AppColors.ink,
                ),
                shape: StadiumBorder(side: BorderSide(color: AppColors.teal)),
                showCheckmark: false,
              ),
          ],
        );
      },
    );
  }

  int _count(OrdersState state, OrderStatus? status) {
    if (status == null) return state.orders.length;
    return state.orders.where((o) => o.status == status).length;
  }
}
