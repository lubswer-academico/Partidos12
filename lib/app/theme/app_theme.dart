import 'package:flutter/material.dart';

/// Sistema de diseño Material 3 para Partidos14 (modo Operate).
///
/// Prioriza escaneabilidad, alto contraste (≥4.5:1), elevación declarada por
/// bordes limpios de 1px y soporte automático para tema claro y oscuro.
abstract final class AppTheme {
  static const Color _emeraldLight = Color(0xFF0F7A4D);
  static const Color _emeraldDark = Color(0xFF34D399);

  static ThemeData get light {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: _emeraldLight,
      onPrimary: Color(0xFFFFFFFF),
      primaryContainer: Color(0xFFD9F3E6),
      onPrimaryContainer: Color(0xFF073B24),
      secondary: Color(0xFF3F524A),
      onSecondary: Color(0xFFFFFFFF),
      secondaryContainer: Color(0xFFE5ECE8),
      onSecondaryContainer: Color(0xFF1D2C25),
      tertiary: Color(0xFF2B6CB0),
      onTertiary: Color(0xFFFFFFFF),
      tertiaryContainer: Color(0xFFDBEAFE),
      onTertiaryContainer: Color(0xFF1E3A5F),
      error: Color(0xFFDC2626),
      onError: Color(0xFFFFFFFF),
      errorContainer: Color(0xFFFEE2E2),
      onErrorContainer: Color(0xFF7F1D1D),
      surface: Color(0xFFFFFFFF),
      onSurface: Color(0xFF111815),
      onSurfaceVariant: Color(0xFF4F5E58),
      outline: Color(0xFFC5D0CB),
      outlineVariant: Color(0xFFE1E8E4),
      shadow: Color(0x14000000),
      scrim: Color(0x66000000),
      inverseSurface: Color(0xFF1B2420),
      onInverseSurface: Color(0xFFF1F5F3),
      inversePrimary: _emeraldDark,
      surfaceContainerLowest: Color(0xFFFFFFFF),
      surfaceContainerLow: Color(0xFFF6F8F7),
      surfaceContainer: Color(0xFFEEF2F0),
      surfaceContainerHigh: Color(0xFFE6ECE9),
      surfaceContainerHighest: Color(0xFFDDE5E1),
    );

    return _buildTheme(
      colorScheme: colorScheme,
      scaffoldBackground: const Color(0xFFF4F7F5),
    );
  }

  static ThemeData get dark {
    const colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: _emeraldDark,
      onPrimary: Color(0xFF042619),
      primaryContainer: Color(0xFF0D442D),
      onPrimaryContainer: Color(0xFFA7F3D0),
      secondary: Color(0xFF9EB3A9),
      onSecondary: Color(0xFF13221B),
      secondaryContainer: Color(0xFF212E28),
      onSecondaryContainer: Color(0xFFD5E3DC),
      tertiary: Color(0xFF7CC4FA),
      onTertiary: Color(0xFF0B253C),
      tertiaryContainer: Color(0xFF183652),
      onTertiaryContainer: Color(0xFFCCE7FF),
      error: Color(0xFFF87171),
      onError: Color(0xFF450A0A),
      errorContainer: Color(0xFF5C1818),
      onErrorContainer: Color(0xFFFECACA),
      surface: Color(0xFF141B18),
      onSurface: Color(0xFFEDF3F0),
      onSurfaceVariant: Color(0xFF9BA9A3),
      outline: Color(0xFF394842),
      outlineVariant: Color(0xFF24302B),
      shadow: Color(0x66000000),
      scrim: Color(0x99000000),
      inverseSurface: Color(0xFFEDF3F0),
      onInverseSurface: Color(0xFF141B18),
      inversePrimary: _emeraldLight,
      surfaceContainerLowest: Color(0xFF0C110F),
      surfaceContainerLow: Color(0xFF141B18),
      surfaceContainer: Color(0xFF1A231F),
      surfaceContainerHigh: Color(0xFF212C27),
      surfaceContainerHighest: Color(0xFF293630),
    );

    return _buildTheme(
      colorScheme: colorScheme,
      scaffoldBackground: const Color(0xFF0D1210),
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required Color scaffoldBackground,
  }) {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBackground,
    );

    return base.copyWith(
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: base.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
          color: colorScheme.onSurface,
        ),
        shape: Border(
          bottom: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      cardTheme: CardThemeData(
        color: colorScheme.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          side: BorderSide(color: colorScheme.outline),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      datePickerTheme: DatePickerThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }
}
