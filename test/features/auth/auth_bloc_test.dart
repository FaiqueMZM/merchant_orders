import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:merchant_orders/features/auth/bloc/auth_bloc.dart';
import 'package:merchant_orders/features/auth/data/auth_repository.dart';
import 'package:merchant_orders/features/auth/data/merchant.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late _MockAuthRepository repository;
  const merchant = Merchant(name: 'Iphone Store', email: 'demo@merchant.lk');

  setUp(() => repository = _MockAuthRepository());

  LoginSubmitted loginEvent() => LoginSubmitted(
    email: 'demo@merchant.lk',
    password: 'password123',
    rememberMe: true,
  );

  void stubLogin(Future<Merchant> Function() answer) {
    when(
      () => repository.login(
        email: any(named: 'email'),
        password: any(named: 'password'),
        rememberMe: any(named: 'rememberMe'),
      ),
    ).thenAnswer((_) => answer());
  }

  blocTest<AuthBloc, AuthState>(
    'app start: a saved session goes straight in',
    build: () {
      when(() => repository.restoreSession()).thenAnswer((_) async => merchant);
      return AuthBloc(repository);
    },
    act: (bloc) => bloc.add(AppStarted()),
    expect: () => [isA<AuthAuthenticated>()],
  );

  blocTest<AuthBloc, AuthState>(
    'login success: loading, then authenticated',
    build: () {
      stubLogin(() async => merchant);
      return AuthBloc(repository);
    },
    act: (bloc) => bloc.add(loginEvent()),
    expect: () => [isA<AuthLoading>(), isA<AuthAuthenticated>()],
  );

  blocTest<AuthBloc, AuthState>(
    'login failure: loading, then the error message',
    build: () {
      stubLogin(() => Future.error(AuthException('Invalid email or password.')));
      return AuthBloc(repository);
    },
    act: (bloc) => bloc.add(loginEvent()),
    expect: () => [
      isA<AuthLoading>(),
      isA<AuthUnauthenticated>().having(
        (s) => s.message,
        'message',
        'Invalid email or password.',
      ),
    ],
  );
}