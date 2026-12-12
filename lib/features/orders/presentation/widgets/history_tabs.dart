import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/timeline.dart';
import '../../data/order_models.dart';

class OrderHistoryTab extends StatelessWidget {
  const OrderHistoryTab({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    if (order.history.isEmpty) {
      return const Center(child: Text('No history yet.'));
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      child: Timeline(
        children: [
          for (final e in order.history)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  e.title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(e.note, style: const TextStyle(fontSize: 12.5)),
                const SizedBox(height: 8),
                _ActorRow(name: e.actorName, role: e.actorRole),
              ],
            ),
        ],
      ),
    );
  }
}

class InvoiceHistoryTab extends StatelessWidget {
  const InvoiceHistoryTab({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    if (order.invoices.isEmpty) {
      return const Center(child: Text('No invoices yet.'));
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      child: Timeline(
        children: [
          for (final e in order.invoices)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  e.status,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'LKR ${formatAmount(e.amount)}',
                  style: const TextStyle(fontSize: 12.5),
                ),
                const SizedBox(height: 8),
                _ActorRow(name: e.actorName, role: e.actorRole),
              ],
            ),
        ],
      ),
    );
  }
}

class _ActorRow extends StatelessWidget {
  const _ActorRow({required this.name, required this.role});

  final String name;
  final String role;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const CircleAvatar(
          radius: 14,
          backgroundColor: Color(0xFFE3F2FD),
          child: Icon(Icons.person, size: 16, color: AppColors.primaryLight),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(name, style: const TextStyle(fontSize: 12.5)),
            Text(
              role,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
