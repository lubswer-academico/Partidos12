import 'package:partidos14/features/matches/domain/entities/league_matches_group.dart';
import 'package:partidos14/features/matches/domain/entities/match_summary.dart';

/// Servicio puro de dominio encargado de agrupar los partidos por liga
/// y ordenarlos cronológicamente.
class MatchGroupingService {
  const MatchGroupingService();

  List<LeagueMatchesGroup> groupByLeague(List<MatchSummary> matches) {
    if (matches.isEmpty) return const <LeagueMatchesGroup>[];

    final Map<int, List<MatchSummary>> grouped = <int, List<MatchSummary>>{};
    for (final match in matches) {
      grouped.putIfAbsent(match.leagueId, () => <MatchSummary>[]).add(match);
    }

    final List<LeagueMatchesGroup> sections = grouped.entries.map((entry) {
      final leagueMatches = List<MatchSummary>.from(entry.value)
        ..sort((a, b) => a.kickoffDateTime.compareTo(b.kickoffDateTime));
      final first = leagueMatches.first;

      return LeagueMatchesGroup(
        leagueId: first.leagueId,
        leagueName: first.leagueName,
        leagueCountry: first.leagueCountry,
        leagueLogo: first.leagueLogo,
        matches: List<MatchSummary>.unmodifiable(leagueMatches),
      );
    }).toList();

    sections.sort((a, b) {
      final countryCompare = a.leagueCountry.compareTo(b.leagueCountry);
      if (countryCompare != 0) return countryCompare;
      return a.leagueName.compareTo(b.leagueName);
    });

    return List<LeagueMatchesGroup>.unmodifiable(sections);
  }
}
