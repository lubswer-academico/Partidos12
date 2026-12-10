import 'dart:developer' as developer;

import 'package:partidos14/shared/errors/failures.dart';

/// Registra en consola información detallada de errores para diagnóstico.
abstract final class ErrorLogger {
  static void logFailure({
    required String source,
    required Failure failure,
    Object? rawError,
    StackTrace? stackTrace,
  }) {
    final buffer = StringBuffer()
      ..writeln('================ API ERROR DIAGNOSTIC ================')
      ..writeln('Origen        : $source')
      ..writeln('Tipo          : ${failure.type.technicalLabel}')
      ..writeln('Código HTTP   : ${failure.statusCode ?? 'N/A'}')
      ..writeln('Mensaje UI    : ${failure.userMessage}')
      ..writeln('Detalle técn. : ${failure.technicalMessage}');

    if (rawError != null) {
      buffer.writeln('Error crudo   : $rawError');
    }
    buffer.write('======================================================');

    developer.log(
      buffer.toString(),
      name: 'partidos14.$source',
      level: 1000,
      error: rawError,
      stackTrace: stackTrace,
    );
  }
}
