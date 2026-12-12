import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/core/network/api_client.dart';
import 'package:mobile/features/auth/bloc/auth_bloc.dart';
import 'package:mobile/features/auth/data/auth_repository.dart';
import 'package:mobile/features/orders/data/order_repository.dart';
import 'package:mobile/features/pages/login_page/my_widgets.dart';
import 'package:mobile/features/pages/login_page/splash_screen.dart';

// import 'package:mobile/features/pages/profile_page/data/profile_repository.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final client = ApiClient();
  final authRepository = AuthRepository(client);
  // final profileRepository = ProfileRepository(client);
  runApp(MyApp(authRepository: authRepository));
}

class MyApp extends StatelessWidget {
  final AuthRepository authRepository;

  const MyApp({super.key, required this.authRepository});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<OrderRepository>(
      create: (_) => const MockOrderRepository(),
      child: BlocProvider(
        create: (_) => AuthBloc(authRepository),
        child: MaterialApp(
          theme: ThemeData(scaffoldBackgroundColor: Colors.transparent),
          builder: (context, child) => GradientBackground(child: child!),
          title: 'Book Lending',
          debugShowCheckedModeBanner: false,
          //theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
          home: const SplashScreen(),
        ),
      ),
    );
  }
}
