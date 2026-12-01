import 'package:dio/dio.dart';

/// Глобальная конфигурация приложения.
///
/// Значения по умолчанию указывают на живой сервер, поэтому проверяющему
/// достаточно `flutter run` / установить APK без дополнительных настроек.
/// Переопределение: `--dart-define=API_BASE_URL=...`, `--dart-define=MAPBOX_TOKEN=...`.
class AppConfig {
  AppConfig._();

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://blablacar-ru.vercel.app/api/v1',
  );

  /// Публичный токен Mapbox (pk.*). Передаётся через `--dart-define=MAPBOX_TOKEN=pk...`
  /// (в APK). В Web-версии токен подтягивается с сервера (`/config`), чтобы
  /// он не хранился в репозитории.
  static const String mapboxToken = String.fromEnvironment(
    'MAPBOX_TOKEN',
    defaultValue: '',
  );

  /// Токен Mapbox, полученный с сервера при старте приложения.
  static String runtimeMapboxToken = '';

  /// Токен для карт: сначала сборочный, затем серверный.
  static String get effectiveMapboxToken =>
      mapboxToken.trim().isNotEmpty ? mapboxToken : runtimeMapboxToken;

  /// Загружает публичный токен Mapbox с сервера (без авторизации).
  static Future<void> loadRuntimeConfig() async {
    if (mapboxToken.trim().isNotEmpty) return;
    try {
      final res = await Dio(BaseOptions(
        connectTimeout: const Duration(seconds: 5),
        receiveTimeout: const Duration(seconds: 5),
      )).get<Map<String, dynamic>>('$apiBaseUrl/config');
      final token = (res.data?['mapbox_token'] ?? '').toString().trim();
      if (token.startsWith('pk.')) runtimeMapboxToken = token;
    } catch (_) {
      // Карты переключатся на запасные тайлы Carto.
    }
  }

  /// Значение заголовка `X-App-Client` (антибот-проверка на бэкенде).
  static const String appClient = 'blablacar-ru-mobile/1.0.0';

  /// Тестовый SMS-код (заглушка по ТЗ).
  static const String testSmsCode = '111111';

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);
}
