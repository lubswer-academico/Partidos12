import 'package:dio/dio.dart';
import 'package:partidos14/shared/errors/api_error_type.dart';
import 'package:partidos14/shared/errors/error_logger.dart';
import 'package:partidos14/shared/errors/exceptions.dart';
import 'package:partidos14/shared/errors/failures.dart';

/// Traduce excepciones de Dio / API-Football en [Failure] y registra
/// automáticamente el diagnóstico completo en consola.
abstract final class DioErrorMapper {
  /// Valida el formato estándar de respuesta de API-Football v3.
  ///
  /// API-Football suele devolver HTTP 200 incluso cuando la API Key es inválida
  /// o los créditos diarios están agotados, reportándolo en el campo `errors`.
  static Map<String, dynamic> validateApiFootballResponse(
    dynamic data, {
    int? statusCode,
  }) {
    if (data is! Map<String, dynamic>) {
      throw ApiException(
        type: ApiErrorType.invalidResponse,
        statusCode: statusCode,
        userMessage:
            'Recibimos una respuesta inválida del servicio de partidos. Intenta nuevamente más tarde.',
        technicalMessage:
            'Se esperaba un objeto JSON (Map) y se recibió ${data.runtimeType}.',
        rawError: data,
      );
    }

    final rawErrors = data['errors'];
    final apiErrorMessage = _extractApiFootballErrors(rawErrors);
    if (apiErrorMessage != null) {
      throw _classifyApiFootballError(
        apiErrorMessage,
        statusCode: statusCode,
        rawErrors: rawErrors,
      );
    }

    if (data['response'] is! List) {
      throw ApiException(
        type: ApiErrorType.invalidResponse,
        statusCode: statusCode,
        userMessage:
            'Los datos recibidos del servicio de partidos están incompletos o tienen un formato inesperado.',
        technicalMessage:
            'El campo "response" no existe o no es una lista (recibido: ${data['response'].runtimeType}).',
        rawError: data,
      );
    }

    return data;
  }

  /// Convierte cualquier error capturado en [Failure] y lo registra en consola.
  static Failure mapAndLog(
    Object error, {
    required String source,
    StackTrace? stackTrace,
  }) {
    final failure = _map(error);
    ErrorLogger.logFailure(
      source: source,
      failure: failure,
      rawError: error is ApiException ? (error.rawError ?? error) : error,
      stackTrace: stackTrace ?? (error is ApiException ? error.stackTrace : null),
    );
    return failure;
  }

  static Failure _map(Object error) {
    if (error is Failure) {
      return error;
    }

    if (error is ApiException) {
      return Failure(
        type: error.type,
        userMessage: error.userMessage,
        technicalMessage: error.technicalMessage,
        statusCode: error.statusCode,
      );
    }

    if (error is DioException) {
      return _mapDioException(error);
    }

    if (error is FormatException) {
      return Failure(
        type: ApiErrorType.invalidResponse,
        userMessage:
            'No pudimos interpretar la respuesta del servicio de partidos.',
        technicalMessage: 'FormatException: ${error.message}',
      );
    }

    return Failure(
      type: ApiErrorType.unknown,
      userMessage:
          'Ocurrió un error inesperado al consultar los partidos. Intenta nuevamente.',
      technicalMessage: error.toString(),
    );
  }

  static Failure _mapDioException(DioException error) {
    if (error.error is ApiException) {
      final apiError = error.error as ApiException;
      return Failure(
        type: apiError.type,
        userMessage: apiError.userMessage,
        technicalMessage: apiError.technicalMessage,
        statusCode: apiError.statusCode ?? error.response?.statusCode,
      );
    }

    final statusCode = error.response?.statusCode;

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return Failure(
          type: ApiErrorType.timeout,
          statusCode: statusCode,
          userMessage:
              'El servidor tardó demasiado en responder. Verifica tu conexión e intenta de nuevo.',
          technicalMessage:
              'Dio ${error.type.name} en ${error.requestOptions.uri}: ${error.message}',
        );

      case DioExceptionType.connectionError:
        return Failure(
          type: ApiErrorType.network,
          statusCode: statusCode,
          userMessage:
              'No pudimos conectarnos al servicio de partidos. Revisa tu conexión a internet.',
          technicalMessage:
              'Error de conexión en ${error.requestOptions.uri}: ${error.message ?? error.error}',
        );

      case DioExceptionType.badResponse:
        return _mapHttpStatus(
          statusCode: statusCode,
          data: error.response?.data,
          uri: error.requestOptions.uri,
        );

      case DioExceptionType.badCertificate:
        return Failure(
          type: ApiErrorType.network,
          statusCode: statusCode,
          userMessage:
              'No se pudo establecer una conexión segura con el servidor.',
          technicalMessage:
              'Certificado SSL inválido en ${error.requestOptions.uri}: ${error.message}',
        );

      case DioExceptionType.cancel:
        return Failure(
          type: ApiErrorType.unknown,
          statusCode: statusCode,
          userMessage: 'La consulta de partidos fue cancelada.',
          technicalMessage:
              'Petición cancelada en ${error.requestOptions.uri}.',
        );

      case DioExceptionType.unknown:
        return Failure(
          type: ApiErrorType.network,
          statusCode: statusCode,
          userMessage:
              'No fue posible comunicarse con el servicio de partidos. Verifica tu conexión.',
          technicalMessage:
              'Dio unknown error en ${error.requestOptions.uri}: ${error.error ?? error.message}',
        );
    }
  }

  static Failure _mapHttpStatus({
    required int? statusCode,
    required dynamic data,
    required Uri uri,
  }) {
    if (statusCode == 401 || statusCode == 403) {
      return Failure(
        type: ApiErrorType.unauthorized,
        statusCode: statusCode,
        userMessage:
            'No se pudo autenticar con el servicio de partidos. Verifica la clave de acceso de la API.',
        technicalMessage: 'HTTP $statusCode en $uri. Body: $data',
      );
    }

    if (statusCode == 429) {
      return Failure(
        type: ApiErrorType.quotaExceeded,
        statusCode: statusCode,
        userMessage:
            'Se agotaron los créditos o el límite de consultas permitidas por la API. Intenta más tarde.',
        technicalMessage: 'HTTP 429 (Rate limit / cuota agotada) en $uri. Body: $data',
      );
    }

    if (statusCode != null && statusCode >= 500) {
      return Failure(
        type: ApiErrorType.server,
        statusCode: statusCode,
        userMessage:
            'El servicio de partidos no está disponible en este momento. Intenta nuevamente más tarde.',
        technicalMessage: 'Error del servidor HTTP $statusCode en $uri. Body: $data',
      );
    }

    return Failure(
      type: ApiErrorType.invalidResponse,
      statusCode: statusCode,
      userMessage:
          'El servicio devolvió una respuesta no válida al consultar los partidos.',
      technicalMessage: 'HTTP ${statusCode ?? 'desconocido'} en $uri. Body: $data',
    );
  }

  static String? _extractApiFootballErrors(dynamic rawErrors) {
    if (rawErrors == null) return null;

    if (rawErrors is List && rawErrors.isNotEmpty) {
      return rawErrors.map((e) => e.toString()).join(' | ');
    }

    if (rawErrors is Map && rawErrors.isNotEmpty) {
      return rawErrors.entries
          .map((entry) => '${entry.key}: ${entry.value}')
          .join(' | ');
    }

    if (rawErrors is String && rawErrors.trim().isNotEmpty) {
      return rawErrors.trim();
    }

    return null;
  }

  static ApiException _classifyApiFootballError(
    String message, {
    int? statusCode,
    dynamic rawErrors,
  }) {
    final normalized = message.toLowerCase();

    final isQuota = normalized.contains('limit') ||
        normalized.contains('quota') ||
        normalized.contains('requests') ||
        normalized.contains('rate') ||
        normalized.contains('credit') ||
        normalized.contains('plan') ||
        normalized.contains('suspended');

    if (isQuota) {
      return ApiException(
        type: ApiErrorType.quotaExceeded,
        statusCode: statusCode,
        userMessage:
            'Se agotaron los créditos o el límite de consultas diarias de la API. Intenta nuevamente más tarde.',
        technicalMessage: 'API-Football error de cuota: $message',
        rawError: rawErrors,
      );
    }

    final isAuth = normalized.contains('token') ||
        normalized.contains('key') ||
        normalized.contains('auth') ||
        normalized.contains('unauthorized');

    if (isAuth) {
      return ApiException(
        type: ApiErrorType.unauthorized,
        statusCode: statusCode,
        userMessage:
            'No se pudo autenticar con el servicio de partidos. Verifica la configuración de la API Key.',
        technicalMessage: 'API-Football error de autenticación: $message',
        rawError: rawErrors,
      );
    }

    return ApiException(
      type: ApiErrorType.invalidResponse,
      statusCode: statusCode,
      userMessage:
          'El servicio de partidos devolvió una respuesta inválida.',
      technicalMessage: 'API-Football reportó errores: $message',
      rawError: rawErrors,
    );
  }
}
