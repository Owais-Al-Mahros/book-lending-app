import "package:equatable/equatable.dart";
import "package:mobile/models/user.dart";

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object> get props => [];
}

class LoginSubmitted extends AuthEvent {
  final String phone;
  final String password;
  const LoginSubmitted({required this.phone, required this.password});

  @override
  List<Object> get props => [phone, password];
}

class RegisterSubmitted extends AuthEvent {
  final String name;
  final String phone;
  final String password;
  const RegisterSubmitted({
    required this.name,
    required this.phone,
    required this.password,
  });

  @override
  List<Object> get props => [name, phone, password];
}

class AuthCheckRequested extends AuthEvent {
  const AuthCheckRequested();
}

class LogoutRequested extends AuthEvent {
  const LogoutRequested();
}

class AuthUserUpdate extends AuthEvent{
  final User user;
  const AuthUserUpdate(this.user);

  @override
  List<Object> get props => [user];
}