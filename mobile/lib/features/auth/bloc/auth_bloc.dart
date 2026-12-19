import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/core/network/api_exception.dart';
import 'package:mobile/features/auth/data/auth_repository.dart';

import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository;

  AuthBloc(this._authRepository) : super(AuthInitial()) {
    on<LoginSubmitted>(_onLogin);
    on<RegisterSubmitted>(_onRegister);
    on<AuthCheckRequested>(_onAuthCheckRequested);
    on<LogoutRequested>(_onLogout);
    on<AuthUserUpdate>((event, emit) => emit(AuthSuccess(event.user)));
  }

  Future<void> _onLogin(LoginSubmitted event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final authResponse = await _authRepository.login(
        identifier: event.identifier,
        password: event.password,
      );
      emit(AuthSuccess(authResponse.user));
    } on ApiException catch (e) {
      emit(AuthFailure(e.message));
    } catch (_) {
      emit(const AuthFailure('Unexpected error occurred. Please try again.'));
    }
  }

  Future<void> _onRegister(
    RegisterSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      final authResponse = await _authRepository.register(
        name: event.name,
        phone: event.phone,
        email: event.email,
        password: event.password,
      );
      emit(AuthSuccess(authResponse.user));
    } on ApiException catch (e) {
      emit(AuthFailure(e.message));
    } catch (_) {
      emit(const AuthFailure('Unexpected error occurred. Please try again.'));
    }
  }

  Future<void> _onAuthCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (!await _authRepository.hasToken()) {
      emit(AuthUnauthenticated());
      return;
    }

    try {
      final user = await _authRepository.getCurrentUser();
      emit(AuthSuccess(user));
    } on ApiException catch (e) {
      if (e.statusCode == 401) {
        await _authRepository.cleanToken();
      }
      emit(AuthUnauthenticated());
    } catch (_) {
      emit(const AuthFailure('Unexpected error occurred. Please try again.'));
    }
  }

  Future<void> _onLogout(LogoutRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      await _authRepository.logout();
      emit(AuthUnauthenticated());
    } on ApiException catch (e) {
      emit(AuthFailure(e.message));
    } catch (_) {
      emit(const AuthFailure('Unexpected error occurred. Please try again.'));
    }
  }
}
