import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/error_view.dart';
import '../../auth/presentation/widgets/merchant_drawer.dart';
import '../bloc/orders_bloc.dart';
import '../data/order_models.dart';
import '../data/order_status.dart';
import 'widgets/order_details_dialog.dart';
import 'widgets/status_chip.dart';

enum _OrderAction { details, remarks }

class OrderListPage extends StatelessWidget {
  const OrderListPage({super.key, required this.statusKey});

  final String statusKey;

  @override
  Widget build(BuildContext context) {
    final OrderStatus? status = statusKey == 'all'
        ? null
        : OrderStatus.fromKey(statusKey);
    final title = status == null ? 'All Orders' : status.label;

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
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new, size: 20),
                  onPressed: () => context.pop(),
                ),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Download orders',
                  icon: const Icon(Icons.download_outlined),
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Excel download is coming next'),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: BlocBuilder<OrdersBloc, OrdersState>(
              builder: (context, state) => switch (state) {
                OrdersInitial() || OrdersLoading() => const Center(
                  child: CircularProgressIndicator(),
                ),
                OrdersFailure(:final message) => ErrorView(
                  message: message,
                  onRetry: () =>
                      context.read<OrdersBloc>().add(OrdersStarted()),
                ),
                OrdersLoaded(:final orders) => _OrderList(
                  orders: status == null
                      ? orders
                      : orders.where((o) => o.status == status).toList(),
                ),
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderList extends StatelessWidget {
  const _OrderList({required this.orders});

  final List<Order> orders;

  @override
  Widget build(BuildContext context) {
    if (orders.isEmpty) {
      return const Center(
        child: Text(
          'No orders found.',
          style: TextStyle(color: AppColors.textMuted),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      itemCount: orders.length,
      itemBuilder: (context, i) {
        final order = orders[i];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => OrderDetailsDialog.show(context, order.code),
            child: Padding(
              padding: const EdgeInsets.only(left: 16, top: 6, bottom: 6),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      order.code,
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  StatusChip(status: order.status),
                  PopupMenuButton<_OrderAction>(
                    icon: const Icon(
                      Icons.more_vert,
                      color: AppColors.textMuted,
                    ),
                    onSelected: (action) => OrderDetailsDialog.show(
                      context,
                      order.code,
                      initialTab: action == _OrderAction.remarks
                          ? OrderDetailsTab.remarks
                          : OrderDetailsTab.details,
                    ),
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: _OrderAction.details,
                        child: Text('View details'),
                      ),
                      PopupMenuItem(
                        value: _OrderAction.remarks,
                        child: Text('Remarks'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
