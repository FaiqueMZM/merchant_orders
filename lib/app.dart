import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/network/api_client.dart';
import 'core/notifications/notification_service.dart';
import 'core/notifications/push_listener.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/bloc/auth_bloc.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/presentation/login_page.dart';
import 'features/auth/presentation/splash_page.dart';
import 'features/dashboard/bloc/dashboard_bloc.dart';
import 'features/dashboard/data/dashboard_repository.dart';
import 'features/dashboard/presentation/dashboard_page.dart';
import 'features/dashboard/presentation/status_statistics_page.dart';
import 'features/orders/bloc/orders_bloc.dart';
import 'features/orders/data/firestore_orders_repository.dart';
import 'features/orders/data/orders_repository.dart';
import 'features/orders/presentation/order_list_page.dart';
import 'features/orders/presentation/orders_page.dart';

/// Lets the push banner float above whichever screen is showing.
final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

/// App-wide routes. Navigation is triggered from BlocListeners in the pages.
final GoRouter _router = GoRouter(
  navigatorKey: _navigatorKey,
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (_, _) => const SplashPage()),
    GoRoute(path: '/login', builder: (_, _) => const LoginPage()),
    GoRoute(path: '/dashboard', builder: (_, _) => const DashboardPage()),
    GoRoute(
      path: '/status-statistics',
      builder: (_, _) => const StatusStatisticsPage(),
    ),
    GoRoute(
      path: '/orders',
      builder: (_, _) => const OrdersPage(),
      routes: [
        // /orders/all, /orders/confirmed, /orders/delivered, ...
        GoRoute(
          path: ':status',
          builder: (_, state) =>
              OrderListPage(statusKey: state.pathParameters['status']!),
        ),
      ],
    ),
  ],
);

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        // One shared Dio so every repository uses the same settings.
        RepositoryProvider<Dio>(create: (_) => ApiClient.create()),
        RepositoryProvider<AuthRepository>(
          create: (c) => AuthRepository(dio: c.read<Dio>()),
        ),
        RepositoryProvider<DashboardRepository>(
          create: (c) => DashboardRepository(
            dio: c.read<Dio>(),
            tokenProvider: () => c.read<AuthRepository>().token,
          ),
        ),
        RepositoryProvider<OrdersRepository>(
          create: (_) => FirestoreOrdersRepository(),
        ),
        RepositoryProvider<NotificationService>(
          create: (_) => NotificationService(),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>(
            create: (c) =>
                AuthBloc(c.read<AuthRepository>())..add(AppStarted()),
          ),
          BlocProvider<DashboardBloc>(
            create: (c) => DashboardBloc(c.read<DashboardRepository>()),
          ),
          BlocProvider<OrdersBloc>(
            create: (c) =>
                OrdersBloc(c.read<OrdersRepository>())..add(OrdersStarted()),
          ),
        ],
        child: MultiBlocListener(
          listeners: [
            // Logging out from ANY screen: stop push and return to login.
            BlocListener<AuthBloc, AuthState>(
              listenWhen: (previous, current) =>
                  previous is AuthAuthenticated &&
                  current is AuthUnauthenticated,
              listener: (context, _) {
                context.read<NotificationService>().disable();
                _router.go('/login');
              },
            ),
            // Logged in (fresh login or remembered session): start push.
            BlocListener<AuthBloc, AuthState>(
              listenWhen: (_, current) => current is AuthAuthenticated,
              listener: (context, _) =>
                  context.read<NotificationService>().enable(),
            ),
          ],
          child: PushListener(
            navigatorKey: _navigatorKey,
            onView: () => _router.go('/orders/all'),
            child: MaterialApp.router(
              title: 'Merchant Orders',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light,
              routerConfig: _router,
            ),
          ),
        ),
      ),
    );
  }
}
