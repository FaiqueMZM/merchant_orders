import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';

import '../data/route_info.dart';
import '../data/route_service.dart';

sealed class RouteState {}

class RouteLoading extends RouteState {}

class RouteLoaded extends RouteState {
  RouteLoaded(this.route);
  final RouteInfo route;
}

/// Loads the route for one order as soon as it is created. There is no
/// error state: the service falls back to a straight line instead.
class RouteCubit extends Cubit<RouteState> {
  RouteCubit(this._service, {required this.from, required this.to})
    : super(RouteLoading()) {
    _load();
  }

  final RouteService _service;
  final LatLng from;
  final LatLng to;

  Future<void> _load() async {
    final route = await _service.fetchRoute(from, to);
    if (!isClosed) emit(RouteLoaded(route));
  }
}
