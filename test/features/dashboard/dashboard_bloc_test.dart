import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:merchant_orders/features/dashboard/bloc/dashboard_bloc.dart';
import 'package:merchant_orders/features/dashboard/data/dashboard_models.dart';
import 'package:merchant_orders/features/dashboard/data/dashboard_repository.dart';
import 'package:mocktail/mocktail.dart';

class _MockDashboardRepository extends Mock implements DashboardRepository {}

void main() {
  late _MockDashboardRepository repository;

  const summary = DashboardSummary(
    orders: OrderStats(count: 3100, totalDeliveryCharge: 4800),
    finance: FinanceStats(
      invoiceValue: 234100,
      pendingInvoice: 122300,
      paidInvoiceValue: 678700,
      approvedInvoice: 101100,
    ),
    statuses: [],
  );

  setUp(() => repository = _MockDashboardRepository());

  blocTest<DashboardBloc, DashboardState>(
    'loads the dashboard',
    build: () {
      when(() => repository.fetchSummary()).thenAnswer((_) async => summary);
      return DashboardBloc(repository);
    },
    act: (bloc) => bloc.add(DashboardRequested()),
    expect: () => [isA<DashboardLoading>(), isA<DashboardLoaded>()],
  );

  blocTest<DashboardBloc, DashboardState>(
    'shows an error when loading fails',
    build: () {
      when(() => repository.fetchSummary()).thenAnswer(
        (_) => Future.error(DashboardException('No internet connection.')),
      );
      return DashboardBloc(repository);
    },
    act: (bloc) => bloc.add(DashboardRequested()),
    expect: () => [
      isA<DashboardLoading>(),
      isA<DashboardFailure>().having(
        (s) => s.message,
        'message',
        'No internet connection.',
      ),
    ],
  );
}
