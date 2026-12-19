import "package:equatable/equatable.dart";
import "package:mobile/models/user.dart";

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class LoginSubmitted extends AuthEvent {
  final String identifier;
  final String password;
  const LoginSubmitted({required this.identifier, required this.password});

  @override
  List<Object> get props => [identifier, password];
}

class RegisterSubmitted extends AuthEvent {
  final String name;
  final String? phone;
  final String? email;
  final String password;
  const RegisterSubmitted({
    required this.name,
    this.phone,
    this.email,
    required this.password,
  });

  @override
  List<Object?> get props => [name, phone, email, password];
}

class AuthCheckRequested extends AuthEvent {
  const AuthCheckRequested();
}

class LogoutRequested extends AuthEvent {
  const LogoutRequested();
}

class AuthUserUpdate extends AuthEvent {
  final User user;
  const AuthUserUpdate(this.user);

  @override
  List<Object> get props => [user];
}
