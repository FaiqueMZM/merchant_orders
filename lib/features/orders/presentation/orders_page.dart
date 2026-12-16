import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/stat_icon.dart';
import '../../auth/presentation/widgets/merchant_drawer.dart';
import '../bloc/orders_bloc.dart';
import '../data/order_status.dart';
import 'order_status_style.dart';

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  static const List<OrderStatus?> _tiles = [
    null,
    OrderStatus.draft,
    OrderStatus.confirmed,
    OrderStatus.cancelled,
    OrderStatus.delivered,
    OrderStatus.partiallyDelivered,
    OrderStatus.rescheduled,
    OrderStatus.failedToDeliver,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const MerchantDrawer(),
      appBar: AppBar(
        title: const Text(
          'My Orders',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none),
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('No new notifications')),
            ),
          ),
        ],
      ),
      body: BlocBuilder<OrdersBloc, OrdersState>(
        builder: (context, state) => switch (state) {
          OrdersInitial() ||
          OrdersLoading() => const Center(child: CircularProgressIndicator()),
          OrdersFailure(:final message) => ErrorView(
            message: message,
            onRetry: () => context.read<OrdersBloc>().add(OrdersStarted()),
          ),
          OrdersLoaded() => GridView.count(
            padding: const EdgeInsets.all(16),
            crossAxisCount: 2,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: 1.1,
            children: [
              for (final status in _tiles)
                _StatusTile(
                  status: status,
                  count: state.countFor(status),
                  onTap: () => context.push('/orders/${status?.key ?? 'all'}'),
                ),
            ],
          ),
        },
      ),
    );
  }
}

class _StatusTile extends StatelessWidget {
  const _StatusTile({
    required this.status,
    required this.count,
    required this.onTap,
  });

  final OrderStatus? status;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(16),
  ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              StatIcon(
                icon: status?.icon ?? Icons.all_inbox_outlined,
                color: status?.color ?? const Color(0xFF3D5AFE),
                size: 52,
              ),
              const SizedBox(height: 10),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  formatCompact(count),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                status?.label ?? 'All Orders',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
