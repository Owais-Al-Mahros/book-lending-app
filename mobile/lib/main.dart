import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/core/network/api_client.dart';
import 'package:mobile/features/auth/bloc/auth_bloc.dart';
import 'package:mobile/features/auth/data/auth_repository.dart';
import 'package:mobile/features/home/ui/login_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final client = ApiClient();
  final authRepository = AuthRepository(client);

  runApp(MyApp(authRepository: authRepository));
}

class MyApp extends StatelessWidget {
  final AuthRepository authRepository;

  const MyApp({super.key, required this.authRepository});

  @override
  Widget build(BuildContext context) {
    // الـ Bloc فوق MaterialApp ليكون متاح لكل الشاشات
    return BlocProvider(
      create: (_) => AuthBloc(authRepository),
      child: MaterialApp(
        title: 'Book Lending',
        theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
        home: const LoginPage(),
      ),
    );
  }
}