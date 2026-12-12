import 'order_models.dart';

class OrdersException implements Exception {
  OrdersException(this.message);
  final String message;
}

abstract class OrdersRepository {
  Stream<List<Order>> watchOrders();

  Future<void> addRemark({
    required String orderCode,
    required String text,
    required String remarkedBy,
  });
}
