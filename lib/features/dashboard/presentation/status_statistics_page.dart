import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/footer.dart';
import '../../../core/widgets/stat_icon.dart';
import '../bloc/dashboard_bloc.dart';
import '../data/dashboard_models.dart';

class StatusStatisticsPage extends StatefulWidget {
  const StatusStatisticsPage({super.key});

  @override
  State<StatusStatisticsPage> createState() => _StatusStatisticsPageState();
}

class _StatusStatisticsPageState extends State<StatusStatisticsPage> {
  static const int _initialCount = 6; 

  bool _showAll = false;

  Set<String>? _open;

  bool _isOpen(String key, String firstKey) =>
      (_open ?? {firstKey}).contains(key);

  void _toggle(String key, String firstKey) {
    setState(() {
      final open = _open ??= {firstKey};
      open.contains(key) ? open.remove(key) : open.add(key);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Status Statistics',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18),
        ),
      ),
      body: BlocBuilder<DashboardBloc, DashboardState>(
        builder: (context, state) {
          if (state is DashboardFailure) {
            return ErrorView(
              message: state.message,
              onRetry: () =>
                  context.read<DashboardBloc>().add(DashboardRequested()),
            );
          }
          if (state is! DashboardLoaded) {
            return const Center(child: CircularProgressIndicator());
          }

          final statuses = state.summary.statuses;
          if (statuses.isEmpty) {
            return const Center(child: Text('No status data yet.'));
          }

          final firstKey = statuses.first.key;
          final visible = _showAll
              ? statuses
              : statuses.take(_initialCount).toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final stat in visible)
                _StatusTile(
                  stat: stat,
                  isOpen: _isOpen(stat.key, firstKey),
                  onTap: () => _toggle(stat.key, firstKey),
                ),
              if (statuses.length > _initialCount)
                TextButton.icon(
                  onPressed: () => setState(() => _showAll = !_showAll),
                  icon: Icon(_showAll ? Icons.expand_less : Icons.expand_more),
                  label: Text(_showAll ? 'see less' : 'see more'),
                ),
              const PoweredByFooter(),
            ],
          );
        },
      ),
    );
  }
}

({IconData icon, Color color}) _styleFor(String key) => switch (key) {
  'pickup_rider_assigned' => (icon: Icons.add, color: const Color(0xFF7C6BF0)),
  'picked_up' => (icon: Icons.check, color: const Color(0xFFFFA043)),
  'confirmed' => (icon: Icons.check, color: const Color(0xFF2EB872)),
  'cancelled' => (
    icon: Icons.pie_chart_outline,
    color: const Color(0xFFEF5350),
  ),
  'delivered' => (icon: Icons.add, color: const Color(0xFF26C6B0)),
  'partially_delivered' => (icon: Icons.check, color: const Color(0xFF1594D6)),
  'rescheduled' => (icon: Icons.event_repeat, color: const Color(0xFFFFB300)),
  'failed_to_deliver' => (
    icon: Icons.error_outline,
    color: const Color(0xFFD32F2F),
  ),
  'draft' => (icon: Icons.edit_note, color: const Color(0xFF90A4AE)),
  _ => (icon: Icons.circle_outlined, color: AppColors.textMuted),
};

class _StatusTile extends StatelessWidget {
  const _StatusTile({
    required this.stat,
    required this.isOpen,
    required this.onTap,
  });

  final StatusStat stat;
  final bool isOpen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final style = _styleFor(stat.key);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  StatIcon(icon: style.icon, color: style.color, size: 40),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      stat.label,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Icon(
                    isOpen ? Icons.expand_less : Icons.expand_more,
                    color: AppColors.textMuted,
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            alignment: Alignment.topCenter,
            child: isOpen
                ? _Details(stat: stat)
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({required this.stat});

  final StatusStat stat;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _MiniCard(
                  title: 'No of Orders',
                  icon: Icons.arrow_downward,
                  color: const Color(0xFF1594D6),
                  value: stat.orders.toString(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MiniCard(
                  title: 'Delivery Charge',
                  icon: Icons.payments_outlined,
                  color: const Color(0xFF2EB872),
                  value: formatMoney(stat.deliveryCharge),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Ratio  :  ${formatPercent(stat.ratio)}',
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _MiniCard extends StatelessWidget {
  const _MiniCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.value,
  });

  final String title;
  final IconData icon;
  final Color color;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF5FD),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              StatIcon(icon: icon, color: color, size: 36),
              const SizedBox(width: 8),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    value,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
