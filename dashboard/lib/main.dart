import 'package:dashboard/core/config/app_config.dart';
import 'package:dashboard/core/network/api_client.dart';
import 'package:dashboard/core/storage/token_storage.dart';
import 'package:dashboard/features/auth/bloc/auth_bloc.dart';
import 'package:dashboard/features/auth/bloc/auth_event.dart';
import 'package:dashboard/features/auth/data/api_auth_repository.dart';
import 'package:dashboard/features/auth/data/auth_repository.dart';
import 'package:dashboard/features/auth/data/mock_auth_repository.dart';
import 'package:dashboard/features/auth/ui/auth_gate.dart';
import 'package:dashboard/features/orders/data/api_order_repository.dart';
import 'package:dashboard/features/orders/data/mock_order_repository.dart';
import 'package:dashboard/features/orders/data/order_repository.dart';
import 'package:dashboard/features/overview/data/api_stats_repository.dart';
import 'package:dashboard/features/overview/data/mock_stats_repository.dart';
import 'package:dashboard/features/overview/data/stats_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

void main() {
  final tokenStorage = TokenStorage();
  final client = ApiClient(tokenStorage: tokenStorage);

  // --dart-define=USE_MOCK=true  -> fake data, no server needed
  final AuthRepository authRepository = useMockData
      ? MockAuthRepository()
      : ApiAuthRepository(client, tokenStorage);
  final OrderRepository orderRepository = useMockData
      ? MockOrderRepository()
      : ApiOrderRepository(client);
  final StatsRepository statsRepository = useMockData
      ? MockStatsRepository()
      : ApiStatsRepository(client, orderRepository);

  runApp(
    DashboardApp(
      authRepository: authRepository,
      orderRepository: orderRepository,
      statsRepository: statsRepository,
    ),
  );
}

class DashboardApp extends StatelessWidget {
  final AuthRepository authRepository;
  final OrderRepository orderRepository;
  final StatsRepository statsRepository;

  const DashboardApp({
    super.key,
    required this.authRepository,
    required this.orderRepository,
    required this.statsRepository,
  });

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<OrderRepository>.value(value: orderRepository),
        RepositoryProvider<StatsRepository>.value(value: statsRepository),
      ],
      child: BlocProvider(
        create: (_) =>
            AuthBloc(authRepository)..add(const AuthCheckRequested()),
        child: MaterialApp(
          title: 'Library',
          debugShowCheckedModeBanner: false,
          home: const AuthGate(),
        ),
      ),
    );
  }
}
