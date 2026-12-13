import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:merchant_orders/features/orders/data/order_status.dart';
import 'package:merchant_orders/features/tracking/data/route_info.dart';
import 'package:merchant_orders/features/tracking/data/tracking_progress.dart';

void main() {
  // Three points along the equator, one degree apart.
  final route = RouteInfo(
    points: const [LatLng(0, 0), LatLng(0, 1), LatLng(0, 2)],
    distanceMeters: 222000,
    durationSeconds: 3000,
  );

  test('the rider starts at the beginning and ends at the end', () {
    expect(route.splitAt(0).position, const LatLng(0, 0));
    expect(route.splitAt(1).position, const LatLng(0, 2));
  });

  test('half way along the route is the middle point', () {
    expect(route.splitAt(0.5).position.longitude, closeTo(1, 0.01));
  });

  test('orders further along their journey have more progress', () {
    expect(OrderStatus.confirmed.routeProgress, 0);
    expect(OrderStatus.pickedUp.routeProgress, greaterThan(0));
    expect(OrderStatus.delivered.routeProgress, 1);
  });
}
