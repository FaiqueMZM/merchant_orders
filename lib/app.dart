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
import 'features/orders/data/export_store.dart';
import 'features/orders/data/firestore_orders_repository.dart';
import 'features/orders/data/orders_repository.dart';
import 'features/orders/presentation/order_list_page.dart';
import 'features/orders/presentation/orders_page.dart';
import 'features/tracking/data/route_service.dart';
import 'features/tracking/presentation/track_order_page.dart';

final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

final GoRouter _router = GoRouter(
  navigatorKey: _navigatorKey,
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (_, _) => const SplashPage()),
    GoRoute(path: '/login', builder: (_, _) => const LoginPage()),
    GoRoute(
      path: '/dashboard',
      redirect: (context, _) =>
          context.read<NotificationService>().takePendingOpen()
          ? '/orders/all'
          : null,
      builder: (_, _) => const DashboardPage(),
    ),
    GoRoute(
      path: '/status-statistics',
      builder: (_, _) => const StatusStatisticsPage(),
    ),
    GoRoute(
      path: '/orders',
      builder: (_, _) => const OrdersPage(),
      routes: [
        GoRoute(
          path: ':status',
          builder: (_, state) =>
              OrderListPage(statusKey: state.pathParameters['status']!),
        ),
      ],
    ),
    GoRoute(
      path: '/track/:code',
      builder: (_, state) =>
          TrackOrderPage(orderCode: state.pathParameters['code']!),
    ),
  ],
);

void _openOrders(BuildContext context) {
  if (context.read<AuthBloc>().state is AuthAuthenticated) {
    _router.go('/orders/all');
  } else {
    context.read<NotificationService>().holdOpen();
  }
}

// Creates the repositories and BLoCs shared by the whole app, and reacts to login/logout (navigation and push subscription).
class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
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
        RepositoryProvider<ExportStore>(create: (_) => FirestoreExportStore()),
        RepositoryProvider<RouteService>(create: (_) => RouteService()),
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
            BlocListener<AuthBloc, AuthState>(
              listenWhen: (previous, current) =>
                  previous is AuthAuthenticated &&
                  current is AuthUnauthenticated,
              listener: (context, _) {
                context.read<NotificationService>().disable();
                _router.go('/login');
              },
            ),
            BlocListener<AuthBloc, AuthState>(
              listenWhen: (_, current) => current is AuthAuthenticated,
              listener: (context, _) =>
                  context.read<NotificationService>().enable(),
            ),
          ],
          child: Builder(
            builder: (context) => PushListener(
              navigatorKey: _navigatorKey,
              onView: () => _openOrders(context),
              child: MaterialApp.router(
                title: 'Merchant Orders',
                debugShowCheckedModeBanner: false,
                theme: AppTheme.light,
                routerConfig: _router,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
