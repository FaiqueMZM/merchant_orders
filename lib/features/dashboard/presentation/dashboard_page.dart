import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_drawer.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/footer.dart';
import '../../../core/widgets/stat_icon.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../bloc/dashboard_bloc.dart';
import '../data/dashboard_models.dart';
import 'widgets/stat_item.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  @override
  void initState() {
    super.initState();
    context.read<DashboardBloc>().add(DashboardRequested());
  }

  Future<void> _refresh() async {
    final bloc = context.read<DashboardBloc>();
    bloc.add(DashboardRequested(silent: true));
    await bloc.stream.firstWhere((s) => s is! DashboardLoading);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthBloc>().state;
    final merchant = auth is AuthAuthenticated ? auth.merchant : null;

    return MultiBlocListener(
      listeners: [
        BlocListener<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is AuthUnauthenticated) context.go('/login');
          },
        ),
        BlocListener<DashboardBloc, DashboardState>(
          listener: (context, state) {
            if (state is DashboardLoaded && state.refreshError != null) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(state.refreshError!)));
            }
          },
        ),
      ],
      child: Scaffold(
        drawer: AppDrawer(
          merchantName: merchant?.name ?? '',
          merchantEmail: merchant?.email ?? '',
          onLogout: () => context.read<AuthBloc>().add(LogoutRequested()),
        ),
        appBar: AppBar(
          title: const Text(
            'Dashboard',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 20),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.notifications_none),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('No new notifications')),
                );
              },
            ),
          ],
        ),
        body: BlocBuilder<DashboardBloc, DashboardState>(
          builder: (context, state) => switch (state) {
            DashboardInitial() || DashboardLoading() => const Center(
              child: CircularProgressIndicator(),
            ),
            DashboardFailure(:final message) => ErrorView(
              message: message,
              onRetry: () =>
                  context.read<DashboardBloc>().add(DashboardRequested()),
            ),
            DashboardLoaded(:final summary) => RefreshIndicator(
              onRefresh: _refresh,
              child: _DashboardContent(summary: summary),
            ),
          },
        ),
      ),
    );
  }
}

class _DashboardContent extends StatelessWidget {
  const _DashboardContent({required this.summary});

  final DashboardSummary summary;

  @override
  Widget build(BuildContext context) {
    final orders = summary.orders;
    final finance = summary.finance;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        _SectionCard(
          title: 'Orders Statistics',
          borderRadius: 8,
          child: Row(
            children: [
              Expanded(
                child: StatItem(
                  icon: Icons.shopping_bag_outlined,
                  color: const Color(0xFF3D5AFE),
                  value: formatCompact(orders.count),
                  label: 'Orders Count',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatItem(
                  icon: Icons.local_shipping_outlined,
                  color: const Color(0xFFEC407A),
                  value: formatCompact(orders.totalDeliveryCharge),
                  label: 'Total Delivery Charge',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _SectionCard(
          title: 'Finance Statistics',
          borderRadius: 8,
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: StatItem(
                      icon: Icons.receipt_long,
                      color: const Color(0xFF43A047),
                      value: formatCompact(finance.invoiceValue),
                      label: 'Invoice value',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatItem(
                      icon: Icons.pending_actions,
                      color: const Color(0xFF1E88E5),
                      value: formatCompact(finance.pendingInvoice),
                      label: 'Pending Invoice',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: StatItem(
                      icon: Icons.paid_outlined,
                      color: const Color(0xFFFB8C00),
                      value: formatCompact(finance.paidInvoiceValue),
                      label: 'Paid Invoice value',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatItem(
                      icon: Icons.verified_outlined,
                      color: const Color(0xFF2EB872),
                      value: formatCompact(finance.approvedInvoice),
                      label: 'Approved Invoice',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Card(
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(16),
  ),
          child: InkWell(
            onTap: () => context.push('/status-statistics'),
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                children: [
                  StatIcon(icon: Icons.list_alt, color: AppColors.primaryLight),
                  SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      'Status Statistics',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    'show details',
                    style: TextStyle(
                      color: AppColors.primaryLight,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const PoweredByFooter(),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.child,
    this.borderRadius = 16,
  });

  final String title;
  final Widget child;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
        child: Column(
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 20),
            child,
          ],
        ),
      ),
    );
  }
}
