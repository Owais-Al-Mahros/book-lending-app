import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/features/auth/bloc/auth_bloc.dart';
import 'package:mobile/features/auth/bloc/auth_event.dart';
import 'package:mobile/features/auth/bloc/auth_state.dart';
import 'package:mobile/features/pages/home_page/nav_bar_page.dart';
import 'package:mobile/features/pages/home_page/profile_tab_page.dart';
import 'package:mobile/features/pages/login_page/login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;
  bool _minTimePassed = false;
  AuthState? _result;

  @override
  void initState() {
    super.initState();

    _timer = Timer(const Duration(seconds: 3), () {
      _minTimePassed = true;
      _tryNavigate();
    });

    context.read<AuthBloc>().add(const AuthCheckRequested());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _tryNavigate() {
    if (!mounted || !_minTimePassed || _result == null) return;

    final state = _result;
    final Widget next = state is AuthSuccess
        ? NavBarPage(user: state.user,)
        : const LoginScreen();

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => next),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthSuccess || state is AuthUnauthenticated) {
          _result = state;
          _tryNavigate();
        }
      },
      child: Scaffold(
        body: Container(
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage("lib/features/images/background.jpg"),
              fit: BoxFit.cover,
            ),
          ),
          child: Center(
            child: Image.asset(
              "lib/features/images/logo.png",
              height: 250,
              width: 250,
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
    );
  }
}
