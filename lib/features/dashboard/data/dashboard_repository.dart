import 'package:dio/dio.dart';

import '../../../core/network/network_error.dart';
import 'dashboard_models.dart';

class DashboardException implements Exception {
  DashboardException(this.message);
  final String message;
}

class DashboardRepository {
  DashboardRepository({required this._dio, required this._tokenProvider});

  final Dio _dio;
  final String? Function() _tokenProvider;

  Future<DashboardSummary> fetchSummary() async {
    try {
      final res = await _dio.get(
        '/dashboard/summary',
        options: Options(
          headers: {'Authorization': 'Bearer ${_tokenProvider()}'},
        ),
      );
      return DashboardSummary.fromJson(res.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw DashboardException(messageForDioError(e));
    } catch (_) {
      throw DashboardException('Unexpected response from the server.');
    }
  }
}
