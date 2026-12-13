import 'package:cloud_firestore/cloud_firestore.dart' hide Order;

import 'order_mapper.dart';
import 'order_models.dart';
import 'orders_repository.dart';
import 'sample_orders.dart';

class FirestoreOrdersRepository implements OrdersRepository {
  FirestoreOrdersRepository({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _orders =>
      _db.collection('orders');

  @override
  Stream<List<Order>> watchOrders() async* {
    try {
      await _seedIfEmpty();

      final query = _orders.orderBy('createdAt', descending: true);
      await for (final snapshot in query.snapshots()) {
        yield [
          for (final doc in snapshot.docs) OrderMapper.fromMap(doc.data()),
        ];
      }
    } on FirebaseException catch (e) {
      throw OrdersException(_messageFor(e));
    } catch (_) {
      // A document that doesn't have the expected shape.
      throw OrdersException('Some orders could not be read.');
    }
  }

  @override
  Future<void> addRemark({
    required String orderCode,
    required String text,
    required String remarkedBy,
  }) async {
    final remark = Remark(
      remarkedBy: remarkedBy,
      text: text,
      tags: const [],
      date: DateTime.now(),
      readBy: 0,
    );

    try {
      // Without a connection Firestore queues the write and never finishes,
      // so we stop waiting after a while.
      await _orders
          .doc(orderCode)
          .update({
            'remarks': FieldValue.arrayUnion([OrderMapper.remarkToMap(remark)]),
          })
          // Offline writes are queued and never complete, so stop waiting.
          .timeout(const Duration(seconds: 10));
    } on FirebaseException catch (e) {
      throw OrdersException(
        e.code == 'not-found'
            ? 'Order not found.'
            : 'Could not save the remark. Please try again.',
      );
    } on Exception {
      throw OrdersException(
        'Could not save the remark. Check your connection and try again.',
      );
    }
  }

  // Fills an empty database with the demo orders (first run only).
  Future<void> _seedIfEmpty() async {
    final existing = await _orders.limit(1).get();
    if (existing.docs.isNotEmpty) return;

    final batch = _db.batch();
    for (final order in buildSampleOrders()) {
      batch.set(_orders.doc(order.code), OrderMapper.toMap(order));
    }
    await batch.commit();
  }

  String _messageFor(FirebaseException e) => switch (e.code) {
    'unavailable' => 'Cannot reach the server. Check your connection.',
    'permission-denied' =>
      'No permission to read orders. Check the Firestore rules.',
    _ => 'Could not load orders. Please try again.',
  };
}
