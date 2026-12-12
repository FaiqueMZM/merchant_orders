import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/network_error.dart';
import 'dashboard_models.dart';

class DashboardException implements Exception {
  DashboardException(this.message);
  final String message;
}

class DashboardRepository {
  DashboardRepository({
    required this._dio,
    required this._tokenProvider,
  });

  final Dio _dio;
  final String? Function() _tokenProvider;

  Future<DashboardSummary> fetchSummary() async {
    try {
      final Map<String, dynamic> json;
      if (ApiConfig.useFakeBackend) {
        await Future<void>.delayed(const Duration(milliseconds: 800));
        json = _fakeSummary();
      } else {
        final res = await _dio.get(
          '/dashboard/summary',
          options: Options(
            headers: {'Authorization': 'Bearer ${_tokenProvider()}'},
          ),
        );
        json = res.data as Map<String, dynamic>;
      }
      return DashboardSummary.fromJson(json);
    } on DioException catch (e) {
      throw DashboardException(messageForDioError(e));
    } catch (_) {
      throw DashboardException('Unexpected response from the server.');
    }
  }

  Map<String, dynamic> _fakeSummary() => {
    'orders': {'count': 3100, 'totalDeliveryCharge': 4800},
    'finance': {
      'invoiceValue': 234100,
      'pendingInvoice': 122300,
      'paidInvoiceValue': 678700,
      'approvedInvoice': 101100,
    },
    'statuses': [
      {
        'key': 'pickup_rider_assigned',
        'label': 'Pickup Rider Assigned',
        'orders': 76,
        'deliveryCharge': 50371.50,
        'ratio': 67,
      },
      {
        'key': 'picked_up',
        'label': 'Picked Up',
        'orders': 412,
        'deliveryCharge': 128450.00,
        'ratio': 54,
      },
      {
        'key': 'confirmed',
        'label': 'Confirmed',
        'orders': 1240,
        'deliveryCharge': 310900.75,
        'ratio': 82,
      },
      {
        'key': 'cancelled',
        'label': 'Cancelled',
        'orders': 95,
        'deliveryCharge': 22100.00,
        'ratio': 9,
      },
      {
        'key': 'delivered',
        'label': 'Delivered',
        'orders': 980,
        'deliveryCharge': 254300.25,
        'ratio': 91,
      },
      {
        'key': 'partially_delivered',
        'label': 'Partially Delivered',
        'orders': 64,
        'deliveryCharge': 16800.00,
        'ratio': 38,
      },
      {
        'key': 'rescheduled',
        'label': 'Rescheduled',
        'orders': 130,
        'deliveryCharge': 31200.50,
        'ratio': 21,
      },
      {
        'key': 'failed_to_deliver',
        'label': 'Failed To Deliver',
        'orders': 58,
        'deliveryCharge': 14950.00,
        'ratio': 12,
      },
      {
        'key': 'draft',
        'label': 'Draft',
        'orders': 3100,
        'deliveryCharge': 0,
        'ratio': 100,
      },
    ],
  };
}
