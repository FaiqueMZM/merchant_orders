import 'package:dio/dio.dart';

String messageForDioError(DioException e) {
  switch (e.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
      return 'The request timed out. Please try again.';
    case DioExceptionType.connectionError:
      return 'No internet connection.';
    case DioExceptionType.badResponse:
      final code = e.response?.statusCode;
      if (code == 401 || code == 403) {
        return 'Your session has expired. Please log in again.';
      }
      return 'Server error ($code). Please try again later.';
    default:
      return 'Something went wrong. Please try again.';
  }
}
