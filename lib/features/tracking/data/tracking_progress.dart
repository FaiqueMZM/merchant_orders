import '../../orders/data/order_status.dart';

// Where an order is along its route, based on its status.
// There is no live rider location, so position is estimated from the status.
extension OrderStatusTracking on OrderStatus {
  // 0 = still at the pickup point, 1 = at the customer.
  double get routeProgress => switch (this) {
    OrderStatus.draft => 0.0,
    OrderStatus.confirmed => 0.0,
    OrderStatus.cancelled => 0.0,
    OrderStatus.pickupRiderAssigned => 0.08,
    OrderStatus.pickedUp => 0.4,
    OrderStatus.rescheduled => 0.75,
    OrderStatus.failedToDeliver => 0.9,
    OrderStatus.partiallyDelivered => 1.0,
    OrderStatus.delivered => 1.0,
  };

  String get trackingMessage => switch (this) {
    OrderStatus.draft => 'Order not dispatched yet',
    OrderStatus.confirmed => 'Waiting for a pickup rider',
    OrderStatus.cancelled => 'Order cancelled',
    OrderStatus.pickupRiderAssigned => 'Rider is heading to the pickup point',
    OrderStatus.pickedUp => 'On the way to the customer',
    OrderStatus.rescheduled => 'Delivery rescheduled',
    OrderStatus.failedToDeliver => 'Delivery attempt failed',
    OrderStatus.partiallyDelivered => 'Partially delivered',
    OrderStatus.delivered => 'Delivered to the customer',
  };
}
