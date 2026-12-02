import 'package:dio/dio.dart';

import '../config/app_config.dart';
import 'api_exception.dart';
import 'token_storage.dart';

/// HTTP-клиент на Dio с перехватчиками:
/// - добавляет `Authorization: Bearer <jwt>` и `X-App-Client`;
/// - при 401 один раз обновляет токены через `/auth/refresh` и повторяет запрос;
/// - конвертирует ошибки в [ApiException].
class ApiClient {
  final Dio dio;
  final TokenStorage tokens;

  /// Вызывается, когда сессию восстановить нельзя (refresh истёк) — UI уводит на вход.
  void Function()? onSessionExpired;

  ApiClient({required this.tokens, Dio? dio})
      : dio = dio ??
            Dio(BaseOptions(
              baseUrl: AppConfig.apiBaseUrl,
              connectTimeout: AppConfig.connectTimeout,
              receiveTimeout: AppConfig.receiveTimeout,
              contentType: Headers.jsonContentType,
              headers: {'X-App-Client': AppConfig.appClient},
            )) {
    this.dio.interceptors.add(QueuedInterceptorsWrapper(
          onRequest: (options, handler) async {
            final token = await tokens.accessToken;
            if (token != null && options.extra['skipAuth'] != true) {
              options.headers['Authorization'] = 'Bearer $token';
            }
            handler.next(options);
          },
          onError: (error, handler) async {
            final req = error.requestOptions;
            final canRefresh = error.response?.statusCode == 401 &&
                req.extra['skipAuth'] != true &&
                req.extra['retried'] != true;
            if (!canRefresh) return handler.next(error);

            final refreshed = await _tryRefresh();
            if (!refreshed) {
              await tokens.clear();
              onSessionExpired?.call();
              return handler.next(error);
            }
            try {
              req.extra['retried'] = true;
              req.headers['Authorization'] = 'Bearer ${await tokens.accessToken}';
              final response = await this.dio.fetch<dynamic>(req);
              handler.resolve(response);
            } on DioException catch (e) {
              handler.next(e);
            }
          },
        ));
  }

  Future<bool> _tryRefresh() async {
    final refresh = await tokens.refreshToken;
    if (refresh == null) return false;
    try {
      final res = await dio.post<dynamic>(
        '/auth/refresh',
        data: {'refresh_token': refresh},
        options: Options(extra: {'skipAuth': true}),
      );
      final data = (res.data as Map)['data'] as Map;
      await tokens.save(
        access: data['access_token'] as String,
        refresh: data['refresh_token'] as String,
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Выполняет запрос и возвращает поле `data` из ответа `{ ok, data }`.
  Future<T> _send<T>(Future<Response<dynamic>> Function() call) async {
    try {
      final res = await call();
      final body = res.data;
      if (body is Map && body.containsKey('data')) return body['data'] as T;
      return body as T;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<T> get<T>(String path, {Map<String, dynamic>? query}) =>
      _send<T>(() => dio.get<dynamic>(path, queryParameters: _clean(query)));

  Future<T> post<T>(String path, {Object? data, bool auth = true}) =>
      _send<T>(() => dio.post<dynamic>(
            path,
            data: data ?? const <String, dynamic>{},
            options: Options(extra: {'skipAuth': !auth}),
          ));

  Future<T> patch<T>(String path, {Object? data}) =>
      _send<T>(() => dio.patch<dynamic>(path, data: data));

  Future<T> put<T>(String path, {Object? data}) =>
      _send<T>(() => dio.put<dynamic>(path, data: data));

  Future<T> delete<T>(String path, {Object? data}) =>
      _send<T>(() => dio.delete<dynamic>(path, data: data));

  static Map<String, dynamic>? _clean(Map<String, dynamic>? q) {
    if (q == null) return null;
    return Map.of(q)..removeWhere((_, v) => v == null || (v is String && v.isEmpty));
  }
}
