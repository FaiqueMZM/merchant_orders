import 'dart:async';

import 'order_models.dart';
import 'orders_repository.dart';
import 'sample_orders.dart';

/// In-memory version of the orders data, used in tests.
class FakeOrdersRepository implements OrdersRepository {
  FakeOrdersRepository() : _orders = buildSampleOrders();

  List<Order> _orders;
  final _changes = StreamController<List<Order>>.broadcast();

  @override
  Stream<List<Order>> watchOrders() async* {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    yield List.unmodifiable(_orders);
    yield* _changes.stream;
  }

  @override
  Future<void> addRemark({
    required String orderCode,
    required String text,
    required String remarkedBy,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final index = _orders.indexWhere((o) => o.code == orderCode);
    if (index == -1) throw OrdersException('Order not found.');

    final order = _orders[index];
    final remark = Remark(
      remarkedBy: remarkedBy,
      text: text,
      tags: const [],
      date: DateTime.now(),
      readBy: 0,
    );
    _orders = [..._orders]
      ..[index] = order.copyWith(remarks: [...order.remarks, remark]);
    _changes.add(List.unmodifiable(_orders));
  }
}
