import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/error_view.dart';
import '../../auth/presentation/widgets/merchant_drawer.dart';
import '../bloc/export_cubit.dart';
import '../bloc/orders_bloc.dart';
import '../data/export_store.dart';
import '../data/order_models.dart';
import '../data/order_status.dart';
import 'widgets/order_details_dialog.dart';
import 'widgets/status_chip.dart';

enum _OrderAction { details, remarks, track }

const String _xlsxMime =
    'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';

class OrderListPage extends StatelessWidget {
  const OrderListPage({super.key, required this.statusKey});

  final String statusKey;

  @override
  Widget build(BuildContext context) {
    final OrderStatus? status = statusKey == 'all'
        ? null
        : OrderStatus.fromKey(statusKey);
    final title = status == null ? 'All Orders' : status.label;

    return BlocProvider(
      create: (ctx) => ExportCubit(store: ctx.read<ExportStore>()),
      child: BlocListener<ExportCubit, ExportState>(
        listener: (context, state) {
          if (state is ExportSuccess) {
            _shareFile(context, state);
          } else if (state is ExportFailure) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: Colors.red.shade700,
                  behavior: SnackBarBehavior.floating,
                ),
              );
          }
        },
        child: Scaffold(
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
                    _DownloadButton(status: status, title: title),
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
        ),
      ),
    );
  }
}

Future<void> _shareFile(BuildContext context, ExportSuccess export) async {
  final messenger = ScaffoldMessenger.of(context);

  try {
    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile.fromData(
            export.bytes,
            mimeType: _xlsxMime,
            name: export.fileName,
          ),
        ],
        fileNameOverrides: [export.fileName],
        subject: export.fileName,
      ),
    );
  } catch (_) {
    messenger.showSnackBar(
      SnackBar(
        content: const Text('Could not open the share sheet.'),
        backgroundColor: Colors.red.shade700,
        behavior: SnackBarBehavior.floating,
      ),
    );
    return;
  }

  if (!export.cloudSaved) {
    messenger.showSnackBar(
      const SnackBar(
        content: Text('Exported, but the cloud copy could not be saved.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

class _DownloadButton extends StatelessWidget {
  const _DownloadButton({required this.status, required this.title});

  final OrderStatus? status;
  final String title;

  void _export(BuildContext context) {
    final ordersState = context.read<OrdersBloc>().state;
    if (ordersState is! OrdersLoaded) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Orders are still loading.')),
      );
      return;
    }

    final orders = status == null
        ? ordersState.orders
        : ordersState.orders.where((o) => o.status == status).toList();

    context.read<ExportCubit>().export(
      orders: orders,
      statusKey: status?.key ?? 'all',
      statusLabel: title,
    );
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.select((ExportCubit c) => c.state is ExportInProgress);

    if (busy) {
      return const Padding(
        padding: EdgeInsets.all(14),
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2.5),
        ),
      );
    }

    return IconButton(
      tooltip: 'Download orders (Excel)',
      icon: const Icon(Icons.download_outlined),
      onPressed: () => _export(context),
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
                    onSelected: (action) {
                      switch (action) {
                        case _OrderAction.track:
                          context.push('/track/${order.code}');
                        case _OrderAction.remarks:
                          OrderDetailsDialog.show(
                            context,
                            order.code,
                            initialTab: OrderDetailsTab.remarks,
                          );
                        case _OrderAction.details:
                          OrderDetailsDialog.show(context, order.code);
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: _OrderAction.details,
                        child: Text('View details'),
                      ),
                      PopupMenuItem(
                        value: _OrderAction.remarks,
                        child: Text('Remarks'),
                      ),
                      PopupMenuItem(
                        value: _OrderAction.track,
                        child: Text('Track order'),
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
