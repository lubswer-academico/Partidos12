/// Clasificación de errores técnicos al consumir API-Football.
enum ApiErrorType {
  /// Sin conexión a internet, DNS no resuelto o servidor inalcanzable.
  network,

  /// La petición superó el tiempo máximo de espera.
  timeout,

  /// API Key faltante, inválida o sin permisos.
  unauthorized,

  /// Créditos o límite de peticiones de la API agotados.
  quotaExceeded,

  /// La respuesta no cumple el formato esperado o contiene errores de payload.
  invalidResponse,

  /// Error interno del servidor remoto (HTTP 5xx).
  server,

  /// Error no clasificado.
  unknown;

  /// Etiqueta legible del tipo de error para el detalle técnico.
  String get technicalLabel => switch (this) {
    ApiErrorType.network => 'NETWORK_ERROR',
    ApiErrorType.timeout => 'TIMEOUT_ERROR',
    ApiErrorType.unauthorized => 'AUTH_ERROR',
    ApiErrorType.quotaExceeded => 'QUOTA_EXCEEDED',
    ApiErrorType.invalidResponse => 'INVALID_RESPONSE',
    ApiErrorType.server => 'SERVER_ERROR',
    ApiErrorType.unknown => 'UNKNOWN_ERROR',
  };
}
