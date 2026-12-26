import 'package:dashboard/features/auth/bloc/auth_bloc.dart';
import 'package:dashboard/features/auth/bloc/auth_state.dart';
import 'package:dashboard/features/auth/ui/login_page.dart';
import 'package:dashboard/features/shell/dashboard_scope.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Decides what to show: splash -> login page -> dashboard.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        return switch (state) {
          AuthInitial() => const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          ),
          AuthAuthenticated() => const DashboardScope(),
          AuthUnauthenticated() => const LoginPage(),
        };
      },
    );
  }
}
