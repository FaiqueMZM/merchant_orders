import 'package:latlong2/latlong.dart';

/// A driving route plus helpers for placing a rider along it.
class RouteInfo {
  RouteInfo({
    required this.points,
    required this.distanceMeters,
    required this.durationSeconds,
    this.approximate = false,
  }) : _cumulative = _cumulativeLengths(points);

  final List<LatLng> points;
  final double distanceMeters;
  final double durationSeconds;

  /// true when this is just a straight line (road data wasn't available).
  final bool approximate;

  /// Distance from the start to each point, in metres.
  final List<double> _cumulative;

  static List<double> _cumulativeLengths(List<LatLng> points) {
    const distance = Distance();
    final lengths = <double>[0];
    for (var i = 1; i < points.length; i++) {
      lengths.add(
        lengths.last + distance.as(LengthUnit.Meter, points[i - 1], points[i]),
      );
    }
    return lengths;
  }

  /// Splits the route at [fraction] (0 = start, 1 = end) of its length.
  /// Returns the part travelled so far and the point where the split falls.
  ({List<LatLng> travelled, LatLng position}) splitAt(double fraction) {
    final f = fraction.clamp(0.0, 1.0).toDouble();
    final total = _cumulative.last;

    if (f <= 0 || total == 0) {
      return (travelled: [points.first], position: points.first);
    }
    if (f >= 1) return (travelled: points, position: points.last);

    final target = total * f;
    var i = 1;
    while (i < _cumulative.length - 1 && _cumulative[i] < target) {
      i++;
    }

    final segment = _cumulative[i] - _cumulative[i - 1];
    final t = segment == 0 ? 0.0 : (target - _cumulative[i - 1]) / segment;
    final a = points[i - 1];
    final b = points[i];
    final position = LatLng(
      a.latitude + (b.latitude - a.latitude) * t,
      a.longitude + (b.longitude - a.longitude) * t,
    );

    return (travelled: [...points.sublist(0, i), position], position: position);
  }
}
