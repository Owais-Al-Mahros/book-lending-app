import 'package:equatable/equatable.dart';

abstract class ForgotPasswordEvent extends Equatable {
  const ForgotPasswordEvent();

  @override
  List<Object?> get props => [];
}

class ForgotPasswordCodeRequested extends ForgotPasswordEvent {
  final String email;
  const ForgotPasswordCodeRequested({required this.email});

  @override
  List<Object?> get props => [email];
}

class ForgotPasswordResetSubmitted extends ForgotPasswordEvent {
  final String email;
  final String code;
  final String password;
  final String passwordConfirmation;

  const ForgotPasswordResetSubmitted({
    required this.email,
    required this.code,
    required this.password,
    required this.passwordConfirmation,
  });

  @override
  List<Object?> get props => [email, code, password, passwordConfirmation];
}