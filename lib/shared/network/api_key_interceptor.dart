import 'package:dio/dio.dart';
import 'package:partidos14/shared/constants/api_constants.dart';
import 'package:partidos14/shared/errors/api_error_type.dart';
import 'package:partidos14/shared/errors/exceptions.dart';

/// Interceptor centralizado que agrega el header `x-apisports-key` a cada
/// petición dirigida a API-Football.
class ApiKeyInterceptor extends Interceptor {
  ApiKeyInterceptor({String? apiKey}) : _apiKey = apiKey ?? ApiConstants.apiKey;

  final String _apiKey;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (_apiKey.trim().isEmpty) {
      handler.reject(
        DioException(
          requestOptions: options,
          type: DioExceptionType.badResponse,
          error: const ApiException(
            type: ApiErrorType.unauthorized,
            userMessage:
                'No se pudo autenticar con el servicio de partidos. Falta configurar la clave de la API.',
            technicalMessage:
                'API_FOOTBALL_KEY está vacía. Ejecuta la app con --dart-define=API_FOOTBALL_KEY=tu_clave.',
          ),
        ),
      );
      return;
    }

    options.headers[ApiConstants.apiKeyHeader] = _apiKey;
    handler.next(options);
  }
}
