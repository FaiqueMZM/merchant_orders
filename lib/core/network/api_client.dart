import 'package:dio/dio.dart';

/// Central place for backend settings.
class ApiConfig {
  ApiConfig._();

  /// TEMPORARY: lets us build the UI before the Postman mock server exists.
  /// Set to false and fill in [baseUrl] once the mock server is ready.
  static const bool useFakeBackend = true;

  /// Postman mock server URL (we'll create it in a later step).
  static const String baseUrl = 'https://REPLACE-ME.mock.pstmn.io';
}

class ApiClient {
  ApiClient._();

  static Dio create() => Dio(
    BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {'Content-Type': 'application/json'},
    ),
  );
}
