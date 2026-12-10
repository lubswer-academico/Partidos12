import 'package:flutter/material.dart';
import 'package:partidos14/features/matches/domain/entities/match_summary.dart';
import 'package:partidos14/shared/utils/date_formatter.dart';

/// Tarjeta de partido con equipos (y escudos), marcador o "vs" si no ha
/// comenzado, y hora de inicio en la zona horaria local del dispositivo.
class MatchCard extends StatelessWidget {
  const MatchCard({
    super.key,
    required this.match,
    this.onTap,
  });

  final MatchSummary match;
  final VoidCallback? onTap;

  String get _statusLabel {
    final code = match.statusShort.toUpperCase();
    if (match.isLive) {
      if (code == 'HT') return 'Entretiempo';
      if (match.elapsedMinutes != null) return "En vivo ${match.elapsedMinutes}'";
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
      _ => code,
    };
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final localKickoffTime = DateFormatter.toLocalTime(match.kickoffDateTime);

    final statusBackground = match.isLive
        ? colorScheme.errorContainer
        : colorScheme.surfaceContainer;
    final statusForeground = match.isLive
        ? colorScheme.onErrorContainer
        : colorScheme.onSurfaceVariant;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 11, 14, 13),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.schedule_rounded,
                        size: 14,
                        color: colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        localKickoffTime,
                        style: textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSurfaceVariant,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: statusBackground,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (match.isLive) ...[
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: colorScheme.error,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 5),
                        ],
                        Text(
                          _statusLabel,
                          style: textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: statusForeground,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 11),
              Row(
                children: [
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Text(
                            match.homeTeamName,
                            textAlign: TextAlign.end,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              height: 1.25,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _TeamCrest(logoUrl: match.homeTeamLogo),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    constraints: const BoxConstraints(minWidth: 62),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: match.hasStarted
                          ? colorScheme.primaryContainer
                          : colorScheme.surfaceContainer,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      match.hasStarted
                          ? '${match.homeGoals} - ${match.awayGoals}'
                          : 'vs',
                      textAlign: TextAlign.center,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: match.hasStarted ? 0.4 : 0.2,
                        color: match.hasStarted
                            ? colorScheme.onPrimaryContainer
                            : colorScheme.onSurfaceVariant,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Row(
                      children: [
                        _TeamCrest(logoUrl: match.awayTeamLogo),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            match.awayTeamName,
                            textAlign: TextAlign.start,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              height: 1.25,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TeamCrest extends StatelessWidget {
  const _TeamCrest({this.logoUrl});

  final String? logoUrl;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    if (logoUrl == null || logoUrl!.isEmpty) {
      return Icon(
        Icons.shield_outlined,
        size: 22,
        color: colorScheme.onSurfaceVariant,
      );
    }

    return SizedBox(
      width: 24,
      height: 24,
      child: Image.network(
        logoUrl!,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => Icon(
          Icons.shield_outlined,
          size: 22,
          color: colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
