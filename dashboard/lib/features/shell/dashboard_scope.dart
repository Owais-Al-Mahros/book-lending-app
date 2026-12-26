import 'package:dashboard/features/orders/bloc/orders_bloc.dart';
import 'package:dashboard/features/orders/bloc/orders_event.dart';
import 'package:dashboard/features/orders/bloc/orders_state.dart';
import 'package:dashboard/features/orders/data/order_repository.dart';
import 'package:dashboard/features/overview/bloc/overview_bloc.dart';
import 'package:dashboard/features/overview/bloc/overview_event.dart';
import 'package:dashboard/features/overview/data/stats_repository.dart';
import 'package:dashboard/features/shell/dashboard_shell.dart';
import 'package:dashboard/features/shell/navigation_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Creates the blocs of the dashboard only AFTER the owner logs in
/// (so no request is sent without a token), and drops them on logout.
class DashboardScope extends StatelessWidget {
  const DashboardScope({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => NavigationCubit()),
        BlocProvider(
          create: (context) =>
              OrdersBloc(context.read<OrderRepository>())
                ..add(const OrdersLoadRequested()),
        ),
        BlocProvider(
          create: (context) =>
              OverviewBloc(context.read<StatsRepository>())
                ..add(const OverviewLoadRequested()),
        ),
      ],
      // when an order changes, load the overview numbers again
      child: BlocListener<OrdersBloc, OrdersState>(
        listenWhen: (previous, current) =>
            previous.loadStatus == OrdersLoadStatus.success &&
            current.loadStatus == OrdersLoadStatus.success &&
            !identical(previous.orders, current.orders),
        listener: (context, state) =>
            context.read<OverviewBloc>().add(const OverviewLoadRequested()),
        child: const DashboardShell(),
      ),
    );
  }
}
