import 'dart:typed_data';

import 'package:excel/excel.dart' as xl;

import '../../../core/utils/formatters.dart';
import 'order_models.dart';

class OrdersExcelBuilder {
  static const String sheetName = 'Orders';

  static const List<({String title, double width})> _columns = [
    (title: 'Order Code', width: 16),
    (title: 'Status', width: 22),
    (title: 'Customer', width: 20),
    (title: 'Phone', width: 15),
    (title: 'Email', width: 26),
    (title: 'Destination City', width: 18),
    (title: 'Destination Warehouse', width: 22),
    (title: 'Merchant', width: 16),
    (title: 'COD (Rs)', width: 12),
    (title: 'Weight (kg)', width: 12),
    (title: 'Created On', width: 18),
    (title: 'Remarks', width: 10),
  ];

  Uint8List build(List<Order> orders) {
    final excel = xl.Excel.createExcel(); 
    excel.rename('Sheet1', sheetName);
    final sheet = excel[sheetName];

    final headerStyle = xl.CellStyle(
      bold: true,
      fontColorHex: xl.ExcelColor.white,
      backgroundColorHex: xl.ExcelColor.fromHexString('#033D8C'),
      horizontalAlign: xl.HorizontalAlign.Center,
    );
    for (var i = 0; i < _columns.length; i++) {
      sheet.updateCell(
        xl.CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0),
        xl.TextCellValue(_columns[i].title),
        cellStyle: headerStyle,
      );
      sheet.setColumnWidth(i, _columns[i].width);
    }

    for (final order in orders) {
      sheet.appendRow([
        xl.TextCellValue(order.code),
        xl.TextCellValue(order.status.label),
        xl.TextCellValue(order.customer.name),
        xl.TextCellValue(order.customer.phone),
        xl.TextCellValue(order.customer.email),
        xl.TextCellValue(order.customer.destinationCity),
        xl.TextCellValue(order.customer.destinationWarehouse),
        xl.TextCellValue(order.merchant.name),
        xl.DoubleCellValue(order.cod),
        xl.DoubleCellValue(order.weightKg),
        xl.TextCellValue(formatDateTime(order.createdAt)),
        xl.IntCellValue(order.remarks.length),
      ]);
    }

    final bytes = excel.encode();
    if (bytes == null) throw StateError('Could not encode the workbook.');
    return Uint8List.fromList(bytes);
  }
}
