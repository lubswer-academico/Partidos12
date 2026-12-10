/// Utilidades de formateo de fecha y hora sin dependencias externas.
abstract final class DateFormatter {
  /// Convierte una fecha al formato esperado por API-Football (`YYYY-MM-DD`).
  static String toApiDate(DateTime date) {
    final local = date.toLocal();
    final year = local.year.toString().padLeft(4, '0');
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  /// Convierte un [DateTime] (UTC o con offset) a la hora local del dispositivo
  /// en formato 24h `HH:mm`.
  static String toLocalTime(DateTime dateTime) {
    final local = dateTime.toLocal();
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  /// Formato legible de fecha local (`DD/MM/YYYY`).
  static String toReadableDate(DateTime date) {
    final local = date.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final year = local.year.toString().padLeft(4, '0');
    return '$day/$month/$year';
  }

  /// Normaliza un [DateTime] a medianoche local (sin horas/minutos/segundos).
  static DateTime dateOnly(DateTime date) {
    final local = date.toLocal();
    return DateTime(local.year, local.month, local.day);
  }

  /// Indica si dos fechas corresponden al mismo día calendario local.
  static bool isSameDay(DateTime a, DateTime b) {
    final localA = a.toLocal();
    final localB = b.toLocal();
    return localA.year == localB.year &&
        localA.month == localB.month &&
        localA.day == localB.day;
  }
}
