import 'package:flutter_test/flutter_test.dart';
import 'package:merchant_orders/core/utils/formatters.dart';

void main() {
  test('formatCompact shortens big numbers', () {
    expect(formatCompact(950), '950');
    expect(formatCompact(3100), '3.1k');
    expect(formatCompact(1200000), '1.2M');
  });

  test('formatMoney always shows two decimals', () {
    expect(formatMoney(50371.5), '50371.50');
  });

  test('formatPercent drops decimals for whole numbers', () {
    expect(formatPercent(67), '67%');
    expect(formatPercent(66.5), '66.5%');
  });

  test('formatDateTime uses day/month/year and a 24 hour clock', () {
    expect(formatDateTime(DateTime(2023, 6, 2, 14, 49)), '02/06/2023 14:49');
  });
}
