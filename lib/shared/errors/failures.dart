import 'package:partidos14/shared/errors/api_error_type.dart';

/// Modelo de error seguro para la capa de presentación.
///
/// Expone un mensaje comprensible para el usuario final y un resumen técnico
/// acotado (tipo de error y código de estado HTTP si existe).
class Failure implements Exception {
  const Failure({
    required this.type,
    required this.userMessage,
    required this.technicalMessage,
    this.statusCode,
  });

  final ApiErrorType type;
  final String userMessage;
  final String technicalMessage;
  final int? statusCode;

  /// Resumen técnico pensado para mostrarse al usuario en pantalla
  /// (tipo de error y código de estado HTTP si existe).
  String get technicalSummary {
    if (statusCode != null) {
      return 'Tipo: ${type.technicalLabel} · Código HTTP: $statusCode';
    }
    return 'Tipo: ${type.technicalLabel}';
  }

  @override
  String toString() => 'Failure($technicalSummary): $userMessage';
}
