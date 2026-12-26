import 'package:equatable/equatable.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object> get props => [];
}

/// On app start: is there a saved valid session?
class AuthCheckRequested extends AuthEvent {
  const AuthCheckRequested();
}

class AuthLoginRequested extends AuthEvent {
  final String login;
  final String password;

  const AuthLoginRequested({required this.login, required this.password});

  @override
  List<Object> get props => [login, password];
}

class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}
