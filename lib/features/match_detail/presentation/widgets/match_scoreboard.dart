import 'package:flutter/material.dart';
import 'package:partidos14/features/match_detail/domain/entities/match_detail.dart';

/// Cabecera con equipos local y visitante, escudos y marcador (o "vs" si no ha comenzado).
class MatchScoreboard extends StatelessWidget {
  const MatchScoreboard({
    super.key,
    required this.detail,
  });

  final MatchDetail detail;

  String get _statusLabel {
    final code = detail.statusShort.toUpperCase();
    if (detail.isLive) {
      if (code == 'HT') return 'Entretiempo';
      if (detail.elapsedMinutes != null) return "En vivo ${detail.elapsedMinutes}'";
      return 'En vivo';
    }
    return switch (code) {
      'NS' => 'Por jugar',
      'TBD' => 'Por definir',
      'FT' => 'Finalizado',
      'AET' => 'Prórroga',
      'PEN' => 'Penales',
      'PST' => 'Pospuesto',
      'CANC' => 'Cancelado',
      'ABD' => 'Suspendido',
      _ => detail.statusLong,
    };
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 22),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: detail.isLive
                    ? colorScheme.errorContainer
                    : colorScheme.surfaceContainer,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (detail.isLive) ...[
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: colorScheme.error,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    _statusLabel,
                    style: textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: detail.isLive
                          ? colorScheme.onErrorContainer
                          : colorScheme.onSurfaceVariant,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _TeamColumn(
                    name: detail.homeTeamName,
                    logoUrl: detail.homeTeamLogo,
                    roleLabel: 'Local',
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 14,
                  ),
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 82),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: detail.hasStarted
                          ? colorScheme.primaryContainer
                          : colorScheme.surfaceContainer,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      detail.hasStarted
                          ? '${detail.homeGoals} - ${detail.awayGoals}'
                          : 'vs',
                      textAlign: TextAlign.center,
                      style: textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: detail.hasStarted ? 0.5 : 0.2,
                        color: detail.hasStarted
                            ? colorScheme.onPrimaryContainer
                            : colorScheme.onSurfaceVariant,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: _TeamColumn(
                    name: detail.awayTeamName,
                    logoUrl: detail.awayTeamLogo,
                    roleLabel: 'Visitante',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TeamColumn extends StatelessWidget {
  const _TeamColumn({
    required this.name,
    required this.roleLabel,
    this.logoUrl,
  });

  final String name;
  final String roleLabel;
  final String? logoUrl;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: colorScheme.outlineVariant),
          ),
          child: logoUrl != null && logoUrl!.isNotEmpty
              ? Image.network(
                  logoUrl!,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => Icon(
                    Icons.shield_outlined,
                    size: 32,
                    color: colorScheme.primary,
                  ),
                )
              : Icon(
                  Icons.shield_outlined,
                  size: 32,
                  color: colorScheme.primary,
                ),
        ),
        const SizedBox(height: 12),
        Text(
          name,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
            height: 1.25,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          roleLabel,
          style: textTheme.labelSmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
