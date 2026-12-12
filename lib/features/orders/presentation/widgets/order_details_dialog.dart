import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/timeline.dart';
import '../../bloc/orders_bloc.dart';
import '../../data/order_models.dart';
import 'history_tabs.dart';
import 'remarks_tab.dart';

enum OrderDetailsTab { details, history, invoices, remarks }

/// The "View Order Details" popup. First page shows the order, merchant and
/// customer details; the arrow at the bottom opens the three tabs.
class OrderDetailsDialog extends StatefulWidget {
  const OrderDetailsDialog({
    super.key,
    required this.orderCode,
    this.initialTab = OrderDetailsTab.details,
  });

  final String orderCode;
  final OrderDetailsTab initialTab;

  static Future<void> show(
    BuildContext context,
    String orderCode, {
    OrderDetailsTab initialTab = OrderDetailsTab.details,
  }) => showDialog<void>(
    context: context,
    builder: (_) =>
        OrderDetailsDialog(orderCode: orderCode, initialTab: initialTab),
  );

  @override
  State<OrderDetailsDialog> createState() => _OrderDetailsDialogState();
}

class _OrderDetailsDialogState extends State<OrderDetailsDialog> {
  late bool _showTabs = widget.initialTab != OrderDetailsTab.details;

  int get _tabIndex => switch (widget.initialTab) {
    OrderDetailsTab.invoices => 1,
    OrderDetailsTab.remarks => 2,
    _ => 0,
  };

  @override
  Widget build(BuildContext context) {
    // Read the order from the bloc so the popup updates live
    // (e.g. a new remark appears straight away).
    final order = context.select((OrdersBloc b) {
      final state = b.state;
      return state is OrdersLoaded ? state.byCode(widget.orderCode) : null;
    });

    final maxHeight = math.min(
      MediaQuery.of(context).size.height * 0.78,
      640.0,
    );

    return Dialog(
      backgroundColor: AppColors.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                icon: const Icon(Icons.close, size: 20),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            Expanded(
              child: order == null
                  ? const Center(child: Text('Order not found.'))
                  : AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: _showTabs
                          ? _TabsView(
                              key: const ValueKey('tabs'),
                              order: order,
                              initialIndex: _tabIndex,
                              onShowDetails: () =>
                                  setState(() => _showTabs = false),
                            )
                          : _DetailsView(
                              key: const ValueKey('details'),
                              order: order,
                              onShowTabs: () =>
                                  setState(() => _showTabs = true),
                            ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailsView extends StatelessWidget {
  const _DetailsView({
    super.key,
    required this.order,
    required this.onShowTabs,
  });

  final Order order;
  final VoidCallback onShowTabs;

  @override
  Widget build(BuildContext context) {
    final m = order.merchant;
    final c = order.customer;

    return Column(
      children: [
        const Text(
          'View Order Details',
          style: TextStyle(color: AppColors.textMuted, fontSize: 16),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Timeline(
              children: [
                _OrderHeader(order: order),
                _Section(
                  title: 'Merchant Details',
                  lines: [
                    m.name,
                    m.code,
                    'Pickup Address: ${m.pickupAddress}',
                    'Origin City: ${m.originCity}',
                    'Origin Warehouse: ${m.originWarehouse}',
                  ],
                ),
                _Section(
                  title: 'Customer Details',
                  lines: [
                    c.name,
                    c.address,
                    c.email,
                    c.phone,
                    'Destination City: ${c.destinationCity}',
                    'Destination Warehouse: ${c.destinationWarehouse}',
                  ],
                ),
              ],
            ),
          ),
        ),
        IconButton(
          tooltip: 'History and remarks',
          icon: const Icon(
            Icons.keyboard_double_arrow_down,
            color: AppColors.primaryDark,
          ),
          onPressed: onShowTabs,
        ),
      ],
    );
  }
}

class _OrderHeader extends StatelessWidget {
  const _OrderHeader({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(fontSize: 13, height: 1.5);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: const Color(0xFFE3F2FD),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.receipt_long,
            color: AppColors.primaryLight,
            size: 34,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F6FA),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  order.code,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text('COD: Rs.${formatAmount(order.cod)}', style: style),
              Text('Weight: ${formatAmount(order.weightKg)}kg', style: style),
              Text(
                'Created on: ${formatDateTime(order.createdAt)}',
                style: style,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.lines});

  final String title;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        for (final line in lines)
          Text(line, style: const TextStyle(fontSize: 13, height: 1.6)),
      ],
    );
  }
}

class _TabsView extends StatelessWidget {
  const _TabsView({
    super.key,
    required this.order,
    required this.initialIndex,
    required this.onShowDetails,
  });

  final Order order;
  final int initialIndex;
  final VoidCallback onShowDetails;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      initialIndex: initialIndex,
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: onShowDetails,
              icon: const Icon(Icons.keyboard_arrow_up),
              label: const Text('Order details'),
            ),
          ),
          const TabBar(
            labelColor: AppColors.textPrimary,
            unselectedLabelColor: AppColors.textMuted,
            indicatorColor: AppColors.primaryLight,
            indicatorSize: TabBarIndicatorSize.label,
            dividerColor: Colors.transparent,
            labelStyle: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            tabs: [
              Tab(text: 'Order History'),
              Tab(text: 'Invoice History'),
              Tab(text: 'General Remark'),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: TabBarView(
              children: [
                OrderHistoryTab(order: order),
                InvoiceHistoryTab(order: order),
                RemarksTab(order: order),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
