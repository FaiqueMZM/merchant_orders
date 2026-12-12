String formatCompact(num value) {
  final abs = value.abs();
  if (abs >= 1e9) return '${(value / 1e9).toStringAsFixed(1)}B';
  if (abs >= 1e6) return '${(value / 1e6).toStringAsFixed(1)}M';
  if (abs >= 1e3) return '${(value / 1e3).toStringAsFixed(1)}k';
  return value.toStringAsFixed(value % 1 == 0 ? 0 : 2);
}

String formatMoney(num value) => value.toStringAsFixed(2);

String formatPercent(num value) =>
    '${value % 1 == 0 ? value.toInt() : value.toStringAsFixed(1)}%';

String formatAmount(num value) =>
    value % 1 == 0 ? value.toInt().toString() : value.toStringAsFixed(2);

String _two(int n) => n.toString().padLeft(2, '0');

String formatDateTime(DateTime d) =>
    '${_two(d.day)}/${_two(d.month)}/${d.year} ${_two(d.hour)}:${_two(d.minute)}';