import 'package:flutter/material.dart';
import 'package:partidos14/features/matches/domain/entities/league_matches_group.dart';
import 'package:partidos14/features/matches/domain/entities/match_summary.dart';
import 'package:partidos14/features/matches/presentation/widgets/match_card.dart';

/// Sección visual que agrupa los partidos de una misma liga con jerarquía clara.
class LeagueMatchesSection extends StatelessWidget {
  const LeagueMatchesSection({
    super.key,
    required this.group,
    this.onMatchTap,
  });

  final LeagueMatchesGroup group;
  final void Function(MatchSummary match)? onMatchTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: colorScheme.outlineVariant),
                  ),
                  child: group.leagueLogo != null && group.leagueLogo!.isNotEmpty
                      ? Image.network(
                          group.leagueLogo!,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => Icon(
                            Icons.emoji_events_outlined,
                            size: 18,
                            color: colorScheme.primary,
                          ),
                        )
                      : Icon(
                          Icons.emoji_events_outlined,
                          size: 18,
                          color: colorScheme.primary,
                        ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        group.leagueName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.1,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        group.leagueCountry,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '${group.matches.length}',
                    style: textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colorScheme.onSecondaryContainer,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ),
          ),
          ...group.matches.map(
            (match) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              child: MatchCard(
                match: match,
                onTap: onMatchTap != null ? () => onMatchTap!(match) : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
