import 'package:dashboard/features/orders/bloc/orders_bloc.dart';
import 'package:dashboard/features/orders/bloc/orders_event.dart';
import 'package:dashboard/features/orders/data/mock_order_repository.dart';
import 'package:dashboard/features/shell/dashboard_shell.dart';
import 'package:dashboard/features/shell/navigation_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';

void main() async {
  runApp(const DashboardApp());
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
      ],

      child: MaterialApp(
        title: 'Library',
        debugShowCheckedModeBanner: false,
        home: const DashboardShell(),
      ),
    );
  }
}
