
import 'package:dio/dio.dart';

class AppException implements Exception {
  final String message;

  const AppException(this.message);

  @override
  String toString() => message;
}

AppException mapDioError(DioException e) {
  final data = e.response?.data;

  if (data is Map && data['message'] is String) {
    return AppException(data['message'] as String);
  }

  if (e.type == DioExceptionType.connectionError ||
      e.type == DioExceptionType.connectionTimeout) {
    return const AppException('No internet connection');
  }

  return const AppException('Something went wrong');
}