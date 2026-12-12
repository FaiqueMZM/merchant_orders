import 'package:material_ui/material_ui.dart';

import '../data/order_status.dart';

extension OrderStatusStyle on OrderStatus {
  IconData get icon => switch (this) {
    OrderStatus.draft => Icons.edit_note,
    OrderStatus.confirmed => Icons.check_circle_outline,
    OrderStatus.pickupRiderAssigned => Icons.two_wheeler,
    OrderStatus.pickedUp => Icons.inventory_2_outlined,
    OrderStatus.delivered => Icons.verified_outlined,
    OrderStatus.partiallyDelivered => Icons.done_all,
    OrderStatus.rescheduled => Icons.event_repeat,
    OrderStatus.failedToDeliver => Icons.report_gmailerrorred,
    OrderStatus.cancelled => Icons.cancel_outlined,
  };

  Color get color => switch (this) {
    OrderStatus.draft => const Color(0xFF90A4AE),
    OrderStatus.confirmed => const Color(0xFF1E88E5),
    OrderStatus.pickupRiderAssigned => const Color(0xFF7C6BF0),
    OrderStatus.pickedUp => const Color(0xFFFFA043),
    OrderStatus.delivered => const Color(0xFF2E9E5B),
    OrderStatus.partiallyDelivered => const Color(0xFF00897B),
    OrderStatus.rescheduled => const Color(0xFFFFB300),
    OrderStatus.failedToDeliver => const Color(0xFFBF360C),
    OrderStatus.cancelled => const Color(0xFFE53935),
  };
}
