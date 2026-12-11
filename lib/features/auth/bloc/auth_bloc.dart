import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/auth_repository.dart';
import '../data/merchant.dart';

// ---- Events: things that happen ----
sealed class AuthEvent {}

class AppStarted extends AuthEvent {}

class LoginSubmitted extends AuthEvent {
  LoginSubmitted({
    required this.email,
    required this.password,
    required this.rememberMe,
  });
  final String email;
  final String password;
  final bool rememberMe;
}

class LogoutRequested extends AuthEvent {}

// ---- States: what the UI shows ----
// Deliberately no == override, so two identical errors in a row still
// produce a new state and show the snackbar again.
sealed class AuthState {}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthAuthenticated extends AuthState {
  AuthAuthenticated(this.merchant);
  final Merchant merchant;
}

class AuthUnauthenticated extends AuthState {
  AuthUnauthenticated({this.message});
  final String? message;
}

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._repository) : super(AuthInitial()) {
    on<AppStarted>(_onAppStarted);
    on<LoginSubmitted>(_onLoginSubmitted);
    on<LogoutRequested>(_onLogoutRequested);
  }

  final AuthRepository _repository;

  Future<void> _onAppStarted(AppStarted event, Emitter<AuthState> emit) async {
    // Keep the splash visible long enough to be seen.
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    final merchant = await _repository.restoreSession();
    emit(
      merchant != null ? AuthAuthenticated(merchant) : AuthUnauthenticated(),
    );
  }

  Future<void> _onLoginSubmitted(
    LoginSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      final merchant = await _repository.login(
        email: event.email,
        password: event.password,
        rememberMe: event.rememberMe,
      );
      emit(AuthAuthenticated(merchant));
    } on AuthException catch (e) {
      emit(AuthUnauthenticated(message: e.message));
    }
  }

  Future<void> _onLogoutRequested(
    LogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _repository.logout();
    emit(AuthUnauthenticated());
  }
}
