import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/core/network/api_exception.dart';
import 'package:mobile/features/auth/data/auth_repository.dart';

import 'forgot_password_event.dart';
import 'forgot_password_state.dart';

class ForgotPasswordBloc
    extends Bloc<ForgotPasswordEvent, ForgotPasswordState> {
  final AuthRepository _authRepository;

  ForgotPasswordBloc(this._authRepository) : super(ForgotPasswordInitial()) {
    on<ForgotPasswordCodeRequested>(_onCodeRequested);
    on<ForgotPasswordResetSubmitted>(_onResetSubmitted);
  }

  Future<void> _onCodeRequested(
    ForgotPasswordCodeRequested event,
    Emitter<ForgotPasswordState> emit,
  ) async {
    emit(ForgotPasswordLoading());
    try {
      await _authRepository.forgotPassword(email: event.email);
      emit(const ForgotPasswordCodeSent());
    } on ApiException catch (e) {
      emit(ForgotPasswordFailure(e.message));
    } catch (_) {
      emit(const ForgotPasswordFailure('Unexpected error occurred. Please try again.'));
    }
  }

  Future<void> _onResetSubmitted(
    ForgotPasswordResetSubmitted event,
    Emitter<ForgotPasswordState> emit,
  ) async {
    emit(ForgotPasswordLoading());
    try {
      await _authRepository.resetPassword(
        email: event.email,
        code: event.code,
        password: event.password,
        passwordConfirmation: event.passwordConfirmation,
      );
      emit(const ForgotPasswordResetSuccess());
    } on ApiException catch (e) {
      emit(ForgotPasswordFailure(e.message));
    } catch (_) {
      emit(const ForgotPasswordFailure('Unexpected error occurred. Please try again.'));
    }
  }
}