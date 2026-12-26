import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:mobile/core/network/api_client.dart';
import 'package:mobile/features/auth/bloc/auth_bloc.dart';
import 'package:mobile/features/auth/bloc/auth_state.dart';
import 'package:mobile/features/auth/data/auth_repository.dart';
import 'package:mobile/features/search/bloc/search_bloc.dart';
import 'package:mobile/features/books/bloc/book_bloc.dart';
import 'package:mobile/features/books/data/book_repository.dart';
import 'package:mobile/features/forgot_password/data/forgot_password_repository.dart';
import 'package:mobile/features/cart/bloc/cart_cubit.dart';
import 'package:mobile/features/cart/data/checkout_repository.dart';
import 'package:mobile/features/orders/data/order_repository.dart';
import 'package:mobile/features/pages/login_page/my_widgets.dart';
import 'package:mobile/features/pages/profile_page/data/profile_edit_repository.dart';
import 'package:mobile/features/pages/login_page/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final client = ApiClient();
  final authRepository = AuthRepository(client);
  final booksRepository = BooksRepository(client);

  runApp(
    MyApp(authRepository: authRepository, booksRepository: booksRepository),
  );
}

class MyApp extends StatelessWidget {
  final AuthRepository authRepository;
  final BooksRepository booksRepository;

  const MyApp({
    super.key,
    required this.authRepository,
    required this.booksRepository,
  });

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>.value(
          value: authRepository,
        ),
        RepositoryProvider<OrderRepository>(
          create: (_) => const MockOrderRepository(),
        ),
        RepositoryProvider<OrderRepository>(
          create: (_) => ApiOrderRepository(ApiClient()),
        ),
        RepositoryProvider<ForgotPasswordRepository>(
          create: (_) => ForgotPasswordRepository(ApiClient()),
        ),
        RepositoryProvider<CheckoutRepository>(
          create: (_) => CheckoutRepository(ApiClient()),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => AuthBloc(authRepository)),
          BlocProvider(create: (_) => BooksBloc(booksRepository)),
          BlocProvider(create: (_) => CartCubit()),
          BlocProvider(create: (_) => SearchBloc(booksRepository)),
        ],
        
        child: BlocListener<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is AuthSuccess) {
              context.read<CartCubit>().loadForUser(state.user.id);
            }
          },
          child: MaterialApp(
            theme: ThemeData(scaffoldBackgroundColor: Colors.transparent),
            builder: (context, child) => GradientBackground(child: child!),
            title: 'Book Lending',
            debugShowCheckedModeBanner: false,
            home: const SplashScreen(),
          ),
        ),
      ),
    );
  }
}
