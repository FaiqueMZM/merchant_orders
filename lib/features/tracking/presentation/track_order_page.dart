import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../orders/bloc/orders_bloc.dart';
import '../../orders/data/order_models.dart';
import '../../orders/presentation/widgets/status_chip.dart';
import '../bloc/route_cubit.dart';
import '../data/geo_catalog.dart';
import '../data/route_info.dart';
import '../data/route_service.dart';
import '../data/tracking_progress.dart';

const Color _pickupColor = Color(0xFF2E9E5B);
const Color _destinationColor = Color(0xFFE53935);

/// Shows where an order is on its way from the pickup point to the customer.
class TrackOrderPage extends StatelessWidget {
  const TrackOrderPage({super.key, required this.orderCode});

  final String orderCode;

  @override
  Widget build(BuildContext context) {
    // Watching the bloc means the rider moves when the status changes.
    final state = context.watch<OrdersBloc>().state;
    final order = state is OrdersLoaded ? state.byCode(orderCode) : null;

    if (order == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Track Order')),
        body: Center(
          child: state is OrdersLoaded
              ? const Text('Order not found.')
              : const CircularProgressIndicator(),
        ),
      );
    }

    final from = GeoCatalog.lookup(
      order.merchant.originCity,
      fallback: GeoCatalog.defaultOrigin,
    );
    final to = GeoCatalog.lookup(
      order.customer.destinationCity,
      fallback: GeoCatalog.defaultDestination,
    );

    return BlocProvider(
      // Created once; later status updates only rebuild the screen below.
      create: (ctx) => RouteCubit(ctx.read<RouteService>(), from: from, to: to),
      child: _TrackScreen(order: order, from: from, to: to),
    );
  }
}

class _TrackScreen extends StatefulWidget {
  const _TrackScreen({
    required this.order,
    required this.from,
    required this.to,
  });

  final Order order;
  final LatLng from;
  final LatLng to;

  @override
  State<_TrackScreen> createState() => _TrackScreenState();
}

class _TrackScreenState extends State<_TrackScreen> {
  static const EdgeInsets _fitPadding = EdgeInsets.fromLTRB(48, 80, 48, 320);

  final MapController _mapController = MapController();

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  void _fit(List<LatLng> points) {
    try {
      _mapController.fitCamera(
        CameraFit.bounds(
          bounds: LatLngBounds.fromPoints(points),
          padding: _fitPadding,
        ),
      );
    } catch (_) {
      // The map isn't ready yet; the initial camera already shows both ends.
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Track Order',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18),
        ),
      ),
      body: BlocConsumer<RouteCubit, RouteState>(
        // Zoom to the whole route once it has loaded.
        listener: (context, state) {
          if (state is RouteLoaded) _fit(state.route.points);
        },
        builder: (context, state) {
          final route = state is RouteLoaded ? state.route : null;

          return Stack(
            children: [
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCameraFit: CameraFit.bounds(
                    bounds: LatLngBounds.fromPoints([widget.from, widget.to]),
                    padding: _fitPadding,
                  ),
                  minZoom: 5,
                  maxZoom: 18,
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.faique.merchant_orders',
                  ),
                  if (route != null)
                    _RouteLines(
                      route: route,
                      progress: order.status.routeProgress,
                    ),
                  _Markers(
                    from: widget.from,
                    to: widget.to,
                    route: route,
                    progress: order.status.routeProgress,
                  ),
                ],
              ),
              const Positioned(top: 8, left: 8, child: _Attribution()),
              Positioned(
                top: 8,
                right: 8,
                child: _MapButton(
                  icon: Icons.zoom_out_map,
                  onTap: () => _fit(route?.points ?? [widget.from, widget.to]),
                ),
              ),
              if (route == null)
                const Positioned(
                  top: 56,
                  left: 0,
                  right: 0,
                  child: Center(child: _LoadingChip()),
                ),
              Positioned(
                left: 12,
                right: 12,
                bottom: 0,
                child: SafeArea(
                  minimum: const EdgeInsets.only(bottom: 12),
                  child: _InfoCard(order: order, route: route),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// The road, with the part already travelled in the brand colour.
class _RouteLines extends StatelessWidget {
  const _RouteLines({required this.route, required this.progress});

  final RouteInfo route;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      // Animates from the old progress to the new one when the status changes.
      tween: Tween<double>(end: progress),
      duration: const Duration(milliseconds: 1400),
      curve: Curves.easeInOut,
      builder: (context, value, _) {
        final split = route.splitAt(value);
        return PolylineLayer(
          polylines: [
            Polyline(
              points: route.points,
              strokeWidth: 6,
              color: const Color(0xFFB0BEC5),
            ),
            if (split.travelled.length > 1)
              Polyline(
                points: split.travelled,
                strokeWidth: 6,
                color: AppColors.primaryLight,
              ),
          ],
        );
      },
    );
  }
}

class _Markers extends StatelessWidget {
  const _Markers({
    required this.from,
    required this.to,
    required this.route,
    required this.progress,
  });

  final LatLng from;
  final LatLng to;
  final RouteInfo? route;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final currentRoute = route;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: progress),
      duration: const Duration(milliseconds: 1400),
      curve: Curves.easeInOut,
      builder: (context, value, _) {
        // The rider only appears once the order has left the pickup point.
        final riderAt = (currentRoute != null && progress > 0)
            ? currentRoute.splitAt(value).position
            : null;

        return MarkerLayer(
          markers: [
            Marker(
              point: from,
              width: 44,
              height: 44,
              child: const _RoundMarker(
                icon: Icons.storefront,
                color: _pickupColor,
              ),
            ),
            Marker(
              point: to,
              width: 48,
              height: 48,
              alignment: Alignment.topCenter,
              child: const Icon(
                Icons.location_on,
                size: 48,
                color: _destinationColor,
              ),
            ),
            if (riderAt != null)
              Marker(
                point: riderAt,
                width: 48,
                height: 48,
                child: const _RoundMarker(
                  icon: Icons.two_wheeler,
                  gradient: AppColors.primaryGradient,
                  size: 48,
                ),
              ),
          ],
        );
      },
    );
  }
}

class _RoundMarker extends StatelessWidget {
  const _RoundMarker({
    required this.icon,
    this.color,
    this.gradient,
    this.size = 44,
  });

  final IconData icon;
  final Color? color;
  final Gradient? gradient;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        gradient: gradient,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: const [
          BoxShadow(color: Colors.black38, blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: Icon(icon, color: Colors.white, size: size * 0.5),
    );
  }
}

class _Attribution extends StatelessWidget {
  const _Attribution();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(6),
      ),
      child: const Text(
        '© OpenStreetMap contributors',
        style: TextStyle(fontSize: 10, color: Colors.black87),
      ),
    );
  }
}

class _MapButton extends StatelessWidget {
  const _MapButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 3,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(icon, color: AppColors.primaryDark),
        ),
      ),
    );
  }
}

class _LoadingChip extends StatelessWidget {
  const _LoadingChip();

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 3,
      borderRadius: BorderRadius.circular(20),
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 10),
            Text('Finding route…', style: TextStyle(fontSize: 13)),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.order, required this.route});

  final Order order;
  final RouteInfo? route;

  @override
  Widget build(BuildContext context) {
    final status = order.status;
    final progress = status.routeProgress;
    final r = route;

    return Material(
      color: AppColors.surface,
      elevation: 8,
      shadowColor: Colors.black38,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    order.code,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                StatusChip(status: status),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              status.trackingMessage,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 14),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                const Icon(Icons.storefront, size: 18, color: _pickupColor),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    order.merchant.originCity,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10),
                  child: Icon(
                    Icons.arrow_forward,
                    size: 16,
                    color: AppColors.textMuted,
                  ),
                ),
                const Icon(
                  Icons.location_on,
                  size: 18,
                  color: _destinationColor,
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    order.customer.destinationCity,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _ProgressBar(progress: progress),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _Metric(
                    label: 'Distance',
                    value: r == null ? '—' : _formatDistance(r.distanceMeters),
                  ),
                ),
                Expanded(
                  child: _Metric(
                    label: 'Drive time',
                    value: r == null ? '—' : _formatDuration(r.durationSeconds),
                  ),
                ),
                Expanded(
                  child: _Metric(
                    label: 'Remaining',
                    value: r == null
                        ? '—'
                        : _formatDistance(r.distanceMeters * (1 - progress)),
                  ),
                ),
              ],
            ),
            if (r != null && r.approximate) ...[
              const SizedBox(height: 10),
              const Text(
                'Approximate route: road data is unavailable right now.',
                style: TextStyle(color: AppColors.textMuted, fontSize: 12),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: Stack(
        children: [
          Container(height: 8, color: const Color(0xFFE3EAF2)),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(end: progress),
            duration: const Duration(milliseconds: 1400),
            curve: Curves.easeInOut,
            builder: (context, value, _) => FractionallySizedBox(
              widthFactor: value,
              child: Container(
                height: 8,
                decoration: const BoxDecoration(
                  gradient: AppColors.primaryGradient,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: AppColors.textMuted, fontSize: 12.5),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

String _formatDistance(double meters) => meters >= 1000
    ? '${(meters / 1000).toStringAsFixed(1)} km'
    : '${meters.round()} m';

String _formatDuration(double seconds) {
  final minutes = (seconds / 60).round();
  if (minutes < 60) return '$minutes min';
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  return rest == 0 ? '$hours h' : '$hours h $rest min';
}
