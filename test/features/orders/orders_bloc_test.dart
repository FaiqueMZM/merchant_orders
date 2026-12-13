import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:merchant_orders/features/orders/bloc/orders_bloc.dart';
import 'package:merchant_orders/features/orders/data/order_models.dart';
import 'package:merchant_orders/features/orders/data/order_status.dart';
import 'package:merchant_orders/features/orders/data/orders_repository.dart';
import 'package:merchant_orders/features/orders/data/sample_orders.dart';
import 'package:mocktail/mocktail.dart';

class _MockOrdersRepository extends Mock implements OrdersRepository {}

void main() {
  late _MockOrdersRepository repository;
  final orders = buildSampleOrders();

  setUp(() => repository = _MockOrdersRepository());

  blocTest<OrdersBloc, OrdersState>(
    'loads the orders',
    build: () {
      when(() => repository.watchOrders())
          .thenAnswer((_) => Stream.value(orders));
      return OrdersBloc(repository);
    },
    act: (bloc) => bloc.add(OrdersStarted()),
    expect: () => [
      isA<OrdersLoading>(),
      isA<OrdersLoaded>().having(
        (s) => s.orders.length,
        'length',
        orders.length,
      ),
    ],
  );

  blocTest<OrdersBloc, OrdersState>(
    'shows an error when loading fails',
    build: () {
      when(() => repository.watchOrders()).thenAnswer(
        (_) => Stream<List<Order>>.error(
          OrdersException('Cannot reach the server.'),
        ),
      );
      return OrdersBloc(repository);
    },
    act: (bloc) => bloc.add(OrdersStarted()),
    expect: () => [
      isA<OrdersLoading>(),
      isA<OrdersFailure>().having(
        (s) => s.message,
        'message',
        'Cannot reach the server.',
      ),
    ],
  );

  test('OrdersLoaded counts orders by status and finds them by code', () {
    final loaded = OrdersLoaded(orders);
    final delivered = orders
        .where((o) => o.status == OrderStatus.delivered)
        .length;

    expect(loaded.countFor(null), orders.length);
    expect(loaded.countFor(OrderStatus.delivered), delivered);
    expect(loaded.byCode(orders.first.code)?.code, orders.first.code);
    expect(loaded.byCode('NOPE'), isNull);
  });
}
