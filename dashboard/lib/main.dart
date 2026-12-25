import 'package:dashboard/features/orders/bloc/orders_bloc.dart';
import 'package:dashboard/features/orders/bloc/orders_event.dart';
import 'package:dashboard/features/orders/data/mock_order_repository.dart';
import 'package:dashboard/features/overview/bloc/overview_bloc.dart';
import 'package:dashboard/features/overview/bloc/overview_event.dart';
import 'package:dashboard/features/overview/data/mock_stats_repository.dart';
import 'package:dashboard/features/shell/dashboard_shell.dart';
import 'package:dashboard/features/shell/navigation_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';

void main() async {
  runApp(const DashboardApp());
  final stats = await MockStatsRepository().getStats();
  print(stats.totalBooks);
}

class DashboardApp extends StatelessWidget {
  const DashboardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => NavigationCubit()),
        BlocProvider(
          create: (_) =>
              OrdersBloc(MockOrderRepository())
                ..add(const OrdersLoadRequested()),
        ),
        BlocProvider(
          create: (_) =>
              OverviewBloc(MockStatsRepository())
                ..add(const OverviewLoadRequested()),
        ),
      ],

      child: MaterialApp(
        title: 'Library',
        debugShowCheckedModeBanner: false,
        home: const DashboardShell(),
      ),
    );
  }
}
