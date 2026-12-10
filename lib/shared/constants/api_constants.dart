/// Configuración centralizada de API-Football v3 (solo endpoints del negocio).
///
/// La clave se inyecta sin hardcodearla en el código fuente mediante:
/// - `flutter run --dart-define-from-file=env.json` (recomendado, archivo excluido en .gitignore)
/// - `flutter run --dart-define=API_FOOTBALL_KEY=tu_api_key`
abstract final class ApiConstants {
  static const String baseUrl = 'https://v3.football.api-sports.io';
  static const String fixturesEndpoint = '/fixtures';
  static const String leaguesEndpoint = '/leagues';
  static const String apiKeyHeader = 'x-apisports-key';

  static const String apiKey = String.fromEnvironment('API_FOOTBALL_KEY');

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);
  static const Duration sendTimeout = Duration(seconds: 15);
}
