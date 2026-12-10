import 'package:partidos14/shared/errors/api_error_type.dart';

/// Excepción técnica originada en la capa de infraestructura / red.
class ApiException implements Exception {
  const ApiException({
    required this.type,
    required this.userMessage,
    required this.technicalMessage,
    this.statusCode,
    this.rawError,
    this.stackTrace,
  });

  final ApiErrorType type;
  final String userMessage;
  final String technicalMessage;
  final int? statusCode;
  final Object? rawError;
  final StackTrace? stackTrace;

  @override
  String toString() {
    final statusPart = statusCode != null ? ' (HTTP $statusCode)' : '';
    return 'ApiException[${type.technicalLabel}$statusPart]: $technicalMessage';
  }
}
