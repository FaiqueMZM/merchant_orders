import 'package:dio/dio.dart';

class ApiConfig {
  ApiConfig._();

  static const bool useFakeBackend = true;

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
