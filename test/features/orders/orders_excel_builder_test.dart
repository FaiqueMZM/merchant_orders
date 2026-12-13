import 'package:excel/excel.dart' as xl;
import 'package:flutter_test/flutter_test.dart';
import 'package:merchant_orders/features/orders/data/orders_excel_builder.dart';
import 'package:merchant_orders/features/orders/data/sample_orders.dart';

void main() {
  test('the Excel file has a header row plus one row per order', () {
    final orders = buildSampleOrders().take(5).toList();

    final bytes = OrdersExcelBuilder().build(orders);
    final sheet = xl.Excel.decodeBytes(bytes)['Orders'];

    expect(sheet.maxRows, orders.length + 1);
  });
}
