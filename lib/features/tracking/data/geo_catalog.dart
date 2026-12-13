import 'package:latlong2/latlong.dart';

class GeoCatalog {
  GeoCatalog._();

  static const LatLng defaultOrigin = LatLng(6.8649, 79.8997); // Nugegoda
  static const LatLng defaultDestination = LatLng(
    6.9344,
    79.8428,
  ); // Colombo 01

  static const Map<String, LatLng> _cities = {
    'nugegoda': LatLng(6.8649, 79.8997),
    'colombo 01': LatLng(6.9344, 79.8428),
    'kandy': LatLng(7.2906, 80.6337),
    'galle': LatLng(6.0535, 80.2210),
    'negombo': LatLng(7.2083, 79.8358),
    'kurunegala': LatLng(7.4863, 80.3647),
    'gampaha': LatLng(7.0873, 79.9925),
    'matara': LatLng(5.9549, 80.5550),
  };

  /// Coordinates for [city], or [fallback] when the city isn't in the list.
  static LatLng lookup(String city, {required LatLng fallback}) =>
      _cities[city.trim().toLowerCase()] ?? fallback;
}
