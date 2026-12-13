import 'package:dio/dio.dart';
import 'package:latlong2/latlong.dart';

import 'route_info.dart';

/// Gets a driving route between two points from the public OSRM service.
/// If that fails for any reason, a straight line is used instead so the map
/// still works.
class RouteService {
  RouteService({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: 'https://router.project-osrm.org',
              connectTimeout: const Duration(seconds: 8),
              receiveTimeout: const Duration(seconds: 12),
            ),
          );

  final Dio _dio;

  Future<RouteInfo> fetchRoute(LatLng from, LatLng to) async {
    try {
      final res = await _dio.get(
        '/route/v1/driving/${from.longitude},${from.latitude};'
        '${to.longitude},${to.latitude}',
        queryParameters: {'overview': 'full', 'geometries': 'geojson'},
      );

      final data = res.data as Map<String, dynamic>;
      final routes = data['routes'] as List<dynamic>;
      if (data['code'] != 'Ok' || routes.isEmpty) {
        return _straightLine(from, to);
      }

      final route = routes.first as Map<String, dynamic>;
      final coordinates =
          (route['geometry'] as Map<String, dynamic>)['coordinates']
              as List<dynamic>;

      // GeoJSON order is [longitude, latitude].
      final points = [
        for (final c in coordinates)
          LatLng((c[1] as num).toDouble(), (c[0] as num).toDouble()),
      ];
      if (points.length < 2) return _straightLine(from, to);

      return RouteInfo(
        points: points,
        distanceMeters: (route['distance'] as num).toDouble(),
        durationSeconds: (route['duration'] as num).toDouble(),
      );
    } catch (_) {
      // No network, service down, or unexpected data.
      return _straightLine(from, to);
    }
  }

  RouteInfo _straightLine(LatLng from, LatLng to) {
    final meters = const Distance().as(LengthUnit.Meter, from, to);
    return RouteInfo(
      points: [from, to],
      distanceMeters: meters,
      durationSeconds: meters / 8.3, // roughly 30 km/h
      approximate: true,
    );
  }
}
