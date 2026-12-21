import 'package:dashboard/features/shell/dashboard_shell.dart';
import 'package:dashboard/features/shell/navigation_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const DashboardApp());
}

class DashboardApp extends StatelessWidget {
  const DashboardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => NavigationCubit(),
      child: MaterialApp(
        title: 'Library',
        debugShowCheckedModeBanner: false,
        home: const DashboardShell(),
      ),
    );
  }
}
