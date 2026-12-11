import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/network/api_client.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/bloc/auth_bloc.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/presentation/login_page.dart';
import 'features/auth/presentation/splash_page.dart';
import 'features/dashboard/presentation/dashboard_page.dart';

/// App-wide routes. Navigation is triggered from BlocListeners in the pages.
final GoRouter _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (_, _) => const SplashPage()),
    GoRoute(path: '/login', builder: (_, _) => const LoginPage()),
    GoRoute(path: '/dashboard', builder: (_, _) => const DashboardPage()),
  ],
);

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    // The repository is created once and shared; the bloc is created once
    // and immediately starts checking for a saved session.
    return RepositoryProvider(
      create: (_) => AuthRepository(dio: ApiClient.create()),
      child: Builder(
        builder: (context) => BlocProvider(
          create: (_) =>
              AuthBloc(context.read<AuthRepository>())..add(AppStarted()),
          child: MaterialApp.router(
            title: 'Merchant Orders',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            routerConfig: _router,
          ),
        ),
      ),
    );
  }
}
