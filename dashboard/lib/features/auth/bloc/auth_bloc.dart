import 'package:dashboard/features/auth/bloc/auth_event.dart';
import 'package:dashboard/features/auth/bloc/auth_state.dart';
import 'package:dashboard/features/auth/data/auth_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _repository;

  AuthBloc(this._repository) : super(const AuthInitial()) {
    on<AuthCheckRequested>(_onCheck);
    on<AuthLoginRequested>(_onLogin);
    on<AuthLogoutRequested>(_onLogout);
  }

  Future<void> _onCheck(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      final user = await _repository.restoreSession();
      if (user == null) {
        emit(const AuthUnauthenticated());
      } else {
        emit(AuthAuthenticated(user));
      }
    } catch (e) {
      emit(AuthUnauthenticated(errorMessage: _message(e)));
    }
  }

  Future<void> _onLogin(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthUnauthenticated(isLoading: true));
    try {
      final user = await _repository.login(event.login, event.password);
      emit(AuthAuthenticated(user));
    } catch (e) {
      emit(AuthUnauthenticated(errorMessage: _message(e)));
    }
  }

  Future<void> _onLogout(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _repository.logout();
    emit(const AuthUnauthenticated());
  }

  String _message(Object e) => e.toString().replaceFirst('Exception: ', '');
}
