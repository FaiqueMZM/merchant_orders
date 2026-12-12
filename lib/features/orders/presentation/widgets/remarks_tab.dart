import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/timeline.dart';
import '../../../auth/bloc/auth_bloc.dart';
import '../../bloc/add_remark_cubit.dart';
import '../../data/order_models.dart';
import '../../data/orders_repository.dart';

class RemarksTab extends StatelessWidget {
  const RemarksTab({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthBloc>().state;
    final remarkedBy = auth is AuthAuthenticated
        ? auth.merchant.name
        : 'Merchant';

    final remarks = [...order.remarks]
      ..sort((a, b) => b.date.compareTo(a.date));

    return BlocProvider(
      create: (ctx) => AddRemarkCubit(
        repository: ctx.read<OrdersRepository>(),
        orderCode: order.code,
        remarkedBy: remarkedBy,
      ),
      child: Column(
        children: [
          Expanded(
            child: remarks.isEmpty
                ? const Center(
                    child: Text(
                      'No remarks yet.',
                      style: TextStyle(color: AppColors.textMuted),
                    ),
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                    child: Timeline(
                      children: [
                        for (final r in remarks) _RemarkCard(remark: r),
                      ],
                    ),
                  ),
          ),
          const _AddRemarkBar(),
        ],
      ),
    );
  }
}

class _RemarkCard extends StatelessWidget {
  const _RemarkCard({required this.remark});

  final Remark remark;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Row('Remarked By', Text(remark.remarkedBy)),
        _Row('Remark', Text(remark.text)),
        _Row(
          'Tags',
          remark.tags.isEmpty
              ? const _TagChip('No Specified Tags')
              : Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [for (final t in remark.tags) _TagChip(t)],
                ),
        ),
        _Row('Remark Date', Text(formatDateTime(remark.date))),
        _Row('Read By', Text('${remark.readBy}')),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value);

  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: DefaultTextStyle.merge(
        style: const TextStyle(fontSize: 12.5),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 86, child: Text(label)),
            const Text(':  '),
            Expanded(child: value),
          ],
        ),
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFFFDE8E8),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Color(0xFFC62828),
          fontSize: 11.5,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _AddRemarkBar extends StatefulWidget {
  const _AddRemarkBar();

  @override
  State<_AddRemarkBar> createState() => _AddRemarkBarState();
}

class _AddRemarkBarState extends State<_AddRemarkBar> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final saved = await context.read<AddRemarkCubit>().submit(_controller.text);
    if (saved && mounted) _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AddRemarkCubit, AddRemarkState>(
      builder: (context, state) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 8, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (state.error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 4, left: 4),
                child: Text(
                  state.error!,
                  style: const TextStyle(
                    color: Color(0xFFC62828),
                    fontSize: 12,
                  ),
                ),
              ),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    enabled: !state.submitting,
                    minLines: 1,
                    maxLines: 3,
                    maxLength: 300,
                    textInputAction: TextInputAction.newline,
                    decoration: InputDecoration(
                      hintText: 'Add a remark',
                      isDense: true,
                      counterText: '',
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: Color(0xFFCFD8DC)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(
                          color: AppColors.primaryDark,
                          width: 1.5,
                        ),
                      ),
                      disabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: Color(0xFFECEFF1)),
                      ),
                    ),
                  ),
                ),
                state.submitting
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2.5),
                        ),
                      )
                    : IconButton(
                        tooltip: 'Add remark',
                        icon: const Icon(
                          Icons.send,
                          color: AppColors.primaryDark,
                        ),
                        onPressed: _send,
                      ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
