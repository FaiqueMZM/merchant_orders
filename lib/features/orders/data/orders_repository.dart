import 'order_models.dart';

class OrdersException implements Exception {
  OrdersException(this.message);
  final String message;
}

// Source of orders. watchOrders() is a live stream, so screens update whenever an order changes in the database.
abstract class OrdersRepository {
  Stream<List<Order>> watchOrders();

  Future<void> addRemark({
    required String orderCode,
    required String text,
    required String remarkedBy,
  });
}
