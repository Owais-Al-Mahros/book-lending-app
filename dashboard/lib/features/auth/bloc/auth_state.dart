import 'package:dashboard/features/auth/data/user_model.dart';
import 'package:equatable/equatable.dart';

sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

/// App just started, we are checking the saved session.
class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthAuthenticated extends AuthState {
  final UserModel user;

  const AuthAuthenticated(this.user);

  @override
  List<Object?> get props => [user.id];
}

/// Shows the login page. [isLoading] = a login request is running.
class AuthUnauthenticated extends AuthState {
  final bool isLoading;
  final String? errorMessage;

  const AuthUnauthenticated({this.isLoading = false, this.errorMessage});

  @override
  List<Object?> get props => [isLoading, errorMessage];
}
