import 'package:partidos14/features/matches/domain/entities/match_summary.dart';

/// Agrupación de partidos pertenecientes a una misma liga.
class LeagueMatchesGroup {
  const LeagueMatchesGroup({
    required this.leagueId,
    required this.leagueName,
    required this.leagueCountry,
    required this.matches,
    this.leagueLogo,
  });

  final int leagueId;
  final String leagueName;
  final String leagueCountry;
  final String? leagueLogo;
  final List<MatchSummary> matches;
}
