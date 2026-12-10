import 'package:partidos14/features/matches/domain/entities/match_summary.dart';

/// DTO que mapea un elemento de `response[]` del endpoint `/fixtures` de API-Football v3.
class MatchSummaryModel {
  const MatchSummaryModel({
    required this.id,
    required this.kickoffDateTime,
    required this.statusShort,
    required this.statusLong,
    required this.leagueId,
    required this.leagueName,
    required this.leagueCountry,
    required this.homeTeamName,
    required this.awayTeamName,
    this.elapsedMinutes,
    this.leagueLogo,
    this.homeTeamLogo,
    this.awayTeamLogo,
    this.homeGoals,
    this.awayGoals,
  });

  final int id;
  final DateTime kickoffDateTime;
  final String statusShort;
  final String statusLong;
  final int? elapsedMinutes;
  final int leagueId;
  final String leagueName;
  final String leagueCountry;
  final String? leagueLogo;
  final String homeTeamName;
  final String? homeTeamLogo;
  final String awayTeamName;
  final String? awayTeamLogo;
  final int? homeGoals;
  final int? awayGoals;

  factory MatchSummaryModel.fromJson(Map<String, dynamic> json) {
    final fixture = json['fixture'];
    final league = json['league'];
    final teams = json['teams'];
    final goals = json['goals'];

    if (fixture is! Map<String, dynamic> ||
        league is! Map<String, dynamic> ||
        teams is! Map<String, dynamic>) {
      throw const FormatException(
        'Estructura de partido inválida: faltan fixture, league o teams.',
      );
    }

    final status = fixture['status'] as Map<String, dynamic>?;
    final home = teams['home'] as Map<String, dynamic>?;
    final away = teams['away'] as Map<String, dynamic>?;
    final goalsMap = goals is Map<String, dynamic> ? goals : null;

    final rawDate = fixture['date'] as String?;
    final fixtureId = fixture['id'] as int?;
    final leagueId = league['id'] as int?;

    if (rawDate == null || fixtureId == null || leagueId == null) {
      throw const FormatException(
        'Campos obligatorios faltantes en fixture (id, date o league.id).',
      );
    }

    return MatchSummaryModel(
      id: fixtureId,
      kickoffDateTime: DateTime.parse(rawDate),
      statusShort: (status?['short'] as String?) ?? 'NS',
      statusLong: (status?['long'] as String?) ?? 'Not Started',
      elapsedMinutes: status?['elapsed'] as int?,
      leagueId: leagueId,
      leagueName: (league['name'] as String?) ?? 'Liga sin nombre',
      leagueCountry: (league['country'] as String?) ?? 'Internacional',
      leagueLogo: league['logo'] as String?,
      homeTeamName: (home?['name'] as String?) ?? 'Local',
      homeTeamLogo: home?['logo'] as String?,
      awayTeamName: (away?['name'] as String?) ?? 'Visitante',
      awayTeamLogo: away?['logo'] as String?,
      homeGoals: (goalsMap?['home'] as num?)?.toInt(),
      awayGoals: (goalsMap?['away'] as num?)?.toInt(),
    );
  }

  MatchSummary toEntity() {
    return MatchSummary(
      id: id,
      kickoffDateTime: kickoffDateTime,
      statusShort: statusShort,
      statusLong: statusLong,
      elapsedMinutes: elapsedMinutes,
      leagueId: leagueId,
      leagueName: leagueName,
      leagueCountry: leagueCountry,
      leagueLogo: leagueLogo,
      homeTeamName: homeTeamName,
      homeTeamLogo: homeTeamLogo,
      awayTeamName: awayTeamName,
      awayTeamLogo: awayTeamLogo,
      homeGoals: homeGoals,
      awayGoals: awayGoals,
    );
  }
}
