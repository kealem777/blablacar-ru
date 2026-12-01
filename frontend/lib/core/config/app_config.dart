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
  /// (при пустом значении карта автоматически использует публичные тайлы Carto Voyager).
  static const String mapboxToken = String.fromEnvironment(
    'MAPBOX_TOKEN',
    defaultValue: '',
  );

  /// Значение заголовка `X-App-Client` (антибот-проверка на бэкенде).
  static const String appClient = 'blablacar-ru-mobile/1.0.0';

  /// Тестовый SMS-код (заглушка по ТЗ).
  static const String testSmsCode = '111111';

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);
}
