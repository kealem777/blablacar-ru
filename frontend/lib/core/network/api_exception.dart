import 'package:dio/dio.dart';

/// Единый тип ошибки API для UI.
class ApiException implements Exception {
  final int? statusCode;
  final String code;
  final String message;

  const ApiException({
    required this.code,
    required this.message,
    this.statusCode,
  });

  bool get isUnauthorized => statusCode == 401;
  bool get isRateLimited => statusCode == 429;
  bool get isNetwork => code == 'NETWORK_ERROR';

  factory ApiException.fromDio(DioException e) {
    final response = e.response;
    if (response == null) {
      return const ApiException(
        code: 'NETWORK_ERROR',
        message: 'Нет соединения с сервером. Проверьте интернет и попробуйте снова.',
      );
    }
    final data = response.data;
    if (data is Map && data['error'] is Map) {
      final err = data['error'] as Map;
      return ApiException(
        statusCode: response.statusCode,
        code: (err['code'] ?? 'UNKNOWN').toString(),
        message: (err['message'] ?? 'Ошибка сервера').toString(),
      );
    }
    return ApiException(
      statusCode: response.statusCode,
      code: 'HTTP_${response.statusCode}',
      message: response.statusCode == 429
          ? 'Слишком много запросов. Попробуйте позже.'
          : 'Ошибка сервера (${response.statusCode})',
    );
  }

  @override
  String toString() => message;
}
