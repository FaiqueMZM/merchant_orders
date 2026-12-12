import 'dart:async';

import 'order_models.dart';
import 'order_status.dart';
import 'orders_repository.dart';

class FakeOrdersRepository implements OrdersRepository {
  FakeOrdersRepository() : _orders = _seed();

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


  static List<Order> _seed() {
    const statuses = [
      OrderStatus.confirmed,
      OrderStatus.cancelled,
      OrderStatus.delivered,
      OrderStatus.confirmed,
      OrderStatus.delivered,
      OrderStatus.draft,
      OrderStatus.partiallyDelivered,
      OrderStatus.rescheduled,
      OrderStatus.failedToDeliver,
      OrderStatus.confirmed,
      OrderStatus.cancelled,
      OrderStatus.delivered,
    ];
    return [
      for (var i = 0; i < 24; i++) _order(i, statuses[i % statuses.length]),
    ];
  }

  static Order _order(int i, OrderStatus status) {
    const names = [
      'Mr. John Deo',
      'Ms. Emma Deo',
      'Mr. Kamal Perera',
      'Ms. Nimali Silva',
    ];
    final name = names[i % names.length];
    final cod = 250.0 + (i % 5) * 150;
    final created = DateTime(2026, 12, 1 + i % 10, 9 + i % 8, (i * 7) % 60);

    return Order(
      code: 'CFC00603${(i + 1).toString().padLeft(2, '0')}',
      status: status,
      cod: cod,
      weightKg: 1.0 + (i % 3) * 0.5,
      createdAt: created,
      merchant: const MerchantInfo(
        name: 'Iphone Store',
        code: 'MC-0002',
        pickupAddress: '280, Duplication Road, Colombo',
        originCity: 'Nugegoda',
        originWarehouse: 'Trans Express',
      ),
      customer: CustomerInfo(
        name: name,
        address: 'Nugegoda',
        email: 'customer${i + 1}@gmail.com',
        phone: '0777678340',
        destinationCity: 'Colombo 01',
        destinationWarehouse: 'Trans Express',
      ),
      history: _historyFor(status, cod),
      invoices: _invoicesFor(status),
      remarks: i < 3
          ? [
              Remark(
                remarkedBy: 'Mr. John Deo',
                text: 'Stock sold out',
                tags: const [],
                date: created.add(const Duration(days: 1)),
                readBy: i + 1,
              ),
            ]
          : const [],
    );
  }

  static List<HistoryEvent> _historyFor(OrderStatus status, double cod) {
    const base = [
      'ORDER CONFIRMED',
      'RECEIVED TO ORIGIN WAREHOUSE',
      'ASSIGNED TO DESTINATION RIDER',
    ];
    final steps = switch (status) {
      OrderStatus.draft => ['ORDER CREATED'],
      OrderStatus.confirmed => ['ORDER CREATED', 'ORDER CONFIRMED'],
      OrderStatus.cancelled => [
        'ORDER CREATED',
        'ORDER CONFIRMED',
        'CANCELLED',
      ],
      OrderStatus.delivered => [...base, 'DELIVERED'],
      OrderStatus.partiallyDelivered => [...base, 'PARTIALLY DELIVERED'],
      OrderStatus.rescheduled => [...base, 'RESCHEDULED'],
      OrderStatus.failedToDeliver => [...base, 'FAILED TO DELIVER'],
      OrderStatus.pickupRiderAssigned => [
        'ORDER CONFIRMED',
        'PICKUP RIDER ASSIGNED',
      ],
      OrderStatus.pickedUp => [
        'ORDER CONFIRMED',
        'PICKUP RIDER ASSIGNED',
        'PICKED UP',
      ],
    };
    return [
      for (final title in steps.reversed) 
        HistoryEvent(
          title: title,
          note:
              'Collected COD Rs. ${cod.toStringAsFixed(2)}. Rider: Test 09 Rider',
          actorName: 'Demo Admin',
          actorRole: 'Super Admin',
        ),
    ];
  }

  static List<InvoiceEvent> _invoicesFor(OrderStatus status) {
    InvoiceEvent event(String s) => InvoiceEvent(
      status: s,
      amount: 804,
      actorName: 'Demo Admin',
      actorRole: 'Super Admin',
    );
    return status == OrderStatus.delivered
        ? [event('Approved'), event('Deposited'), event('Pending')]
        : [event('Pending')];
  }
}
