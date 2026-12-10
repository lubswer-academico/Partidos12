import 'package:flutter/material.dart';
import 'package:partidos14/shared/errors/api_error_type.dart';
import 'package:partidos14/shared/errors/failures.dart';

/// Vista reutilizable para el escenario en que la API no responde o devuelve error.
///
/// Muestra un mensaje comprensible para el usuario final y un bloque discreto
/// con el detalle técnico (tipo de error y código de estado HTTP si existe).
class ApiErrorView extends StatelessWidget {
  const ApiErrorView({
    super.key,
    required this.failure,
    this.onRetry,
  });

  final Failure failure;
  final VoidCallback? onRetry;

  IconData get _icon => switch (failure.type) {
    ApiErrorType.network => Icons.wifi_off_rounded,
    ApiErrorType.timeout => Icons.timer_off_outlined,
    ApiErrorType.unauthorized => Icons.lock_outline_rounded,
    ApiErrorType.quotaExceeded => Icons.data_usage_rounded,
    ApiErrorType.invalidResponse => Icons.broken_image_outlined,
    ApiErrorType.server => Icons.cloud_off_rounded,
    ApiErrorType.unknown => Icons.error_outline_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: colorScheme.errorContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _icon,
                  size: 32,
                  color: colorScheme.error,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'No pudimos cargar los partidos',
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                failure.userMessage,
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  height: 1.45,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 18),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: colorScheme.outlineVariant),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Detalle técnico',
                      style: textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    SelectableText(
                      failure.technicalSummary,
                      style: textTheme.bodySmall?.copyWith(
                        fontFamily: 'monospace',
                        color: colorScheme.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              if (onRetry != null) ...[
                const SizedBox(height: 22),
                FilledButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('Reintentar'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
