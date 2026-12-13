import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'orders_repository.dart';

// Where exported Excel files are kept.
abstract class ExportStore {
  Future<void> save({
    required String fileName,
    required Uint8List bytes,
    required String statusLabel,
    required int orderCount,
  });
}

class FirestoreExportStore implements ExportStore {
  FirestoreExportStore({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  // A Firestore document is limited to 1 MiB, so stay safely below it.
  static const int _maxBytes = 900 * 1024;

  final FirebaseFirestore _db;

  @override
  Future<void> save({
    required String fileName,
    required Uint8List bytes,
    required String statusLabel,
    required int orderCount,
  }) async {
    if (bytes.length > _maxBytes) {
      throw OrdersException('The file is too large to store in Firestore.');
    }

    await _db
        .collection('exports')
        .add({
          'fileName': fileName,
          'status': statusLabel,
          'orderCount': orderCount,
          'sizeBytes': bytes.length,
          'createdAt': FieldValue.serverTimestamp(),
          'file': Blob(bytes),
        })
        .timeout(const Duration(seconds: 10));
  }
}
