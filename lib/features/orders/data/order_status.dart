/// Every status an order can have
enum OrderStatus {
  draft('draft', 'Draft'),
  confirmed('confirmed', 'Confirmed'),
  pickupRiderAssigned('pickup_rider_assigned', 'Pickup Rider Assigned'),
  pickedUp('picked_up', 'Picked Up'),
  delivered('delivered', 'Delivered'),
  partiallyDelivered('partially_delivered', 'Partially Delivered'),
  rescheduled('rescheduled', 'Rescheduled'),
  failedToDeliver('failed_to_deliver', 'Failed To Deliver'),
  cancelled('cancelled', 'Cancelled');

  const OrderStatus(this.key, this.label);

  final String key;
  final String label;

  static OrderStatus fromKey(String key) =>
      values.firstWhere((s) => s.key == key, orElse: () => draft);
}
