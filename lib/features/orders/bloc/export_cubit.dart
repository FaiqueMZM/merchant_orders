import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/export_store.dart';
import '../data/order_models.dart';
import '../data/orders_excel_builder.dart';

sealed class ExportState {}

class ExportIdle extends ExportState {}

class ExportInProgress extends ExportState {}

class ExportSuccess extends ExportState {
  ExportSuccess({
    required this.fileName,
    required this.bytes,
    required this.cloudSaved,
  });

  final String fileName;
  final Uint8List bytes;

  final bool cloudSaved;
}

class ExportFailure extends ExportState {
  ExportFailure(this.message);
  final String message;
}

class ExportCubit extends Cubit<ExportState> {
  ExportCubit({
    required this._store,
    OrdersExcelBuilder? builder,
    DateTime Function()? clock,
  }) : _builder = builder ?? OrdersExcelBuilder(),
       _clock = clock ?? DateTime.now,
       super(ExportIdle());

  final ExportStore _store;
  final OrdersExcelBuilder _builder;
  final DateTime Function() _clock;

  Future<void> export({
    required List<Order> orders,
    required String statusKey,
    required String statusLabel,
  }) async {
    if (state is ExportInProgress) return;
    if (orders.isEmpty) {
      emit(ExportFailure('There are no orders to export.'));
      return;
    }

    emit(ExportInProgress());
    try {
      final bytes = _builder.build(orders);
      final fileName = 'orders_${statusKey}_${_stamp(_clock())}.xlsx';

      var cloudSaved = true;
      try {
        await _store.save(
          fileName: fileName,
          bytes: bytes,
          statusLabel: statusLabel,
          orderCount: orders.length,
        );
      } on Exception {
        cloudSaved = false;
      }

      emit(
        ExportSuccess(fileName: fileName, bytes: bytes, cloudSaved: cloudSaved),
      );
    } catch (_) {
      emit(ExportFailure('Could not create the Excel file.'));
    }
  }

  static String _two(int n) => n.toString().padLeft(2, '0');

  /// 20261212_1530
  static String _stamp(DateTime d) =>
      '${d.year}${_two(d.month)}${_two(d.day)}_${_two(d.hour)}${_two(d.minute)}';
}
