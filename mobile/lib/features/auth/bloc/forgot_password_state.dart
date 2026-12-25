import 'package:equatable/equatable.dart';

abstract class ForgotPasswordState extends Equatable {
  const ForgotPasswordState();

  @override
  List<Object?> get props => [];
}

class ForgotPasswordInitial extends ForgotPasswordState {}

class ForgotPasswordLoading extends ForgotPasswordState {}

class ForgotPasswordCodeSent extends ForgotPasswordState {
  final String message;
  const ForgotPasswordCodeSent({
    this.message = 'The code has been sent to your email.',
  });

  @override
  List<Object?> get props => [message];
}

class ForgotPasswordResetSuccess extends ForgotPasswordState {
  final String message;
  const ForgotPasswordResetSuccess({
    this.message = 'Password reset successfully.',
  });

  @override
  List<Object?> get props => [message];
}

class ForgotPasswordFailure extends ForgotPasswordState {
  final String message;
  const ForgotPasswordFailure(this.message);

  @override
  List<Object?> get props => [message];
}