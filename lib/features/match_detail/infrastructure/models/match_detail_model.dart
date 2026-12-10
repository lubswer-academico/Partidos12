import 'package:partidos14/features/match_detail/domain/entities/match_detail.dart';

/// DTO que mapea un elemento de `/fixtures?id=<id>` de API-Football v3.
class MatchDetailModel {
  const MatchDetailModel({
    required this.id,
    required this.kickoffDateTime,
    required this.statusShort,
    required this.statusLong,
    required this.leagueName,
    required this.leagueCountry,
    required this.homeTeamName,
    required this.awayTeamName,
    this.elapsedMinutes,
    this.leagueLogo,
    this.round,
    this.venueName,
    this.venueCity,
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
  final String leagueName;
  final String leagueCountry;
  final String? leagueLogo;
  final String? round;
  final String? venueName;
  final String? venueCity;
  final String homeTeamName;
  final String? homeTeamLogo;
  final String awayTeamName;
  final String? awayTeamLogo;
  final int? homeGoals;
  final int? awayGoals;

  factory MatchDetailModel.fromJson(Map<String, dynamic> json) {
    final fixture = json['fixture'];
    final league = json['league'];
    final teams = json['teams'];
    final goals = json['goals'];

    if (fixture is! Map<String, dynamic> ||
        league is! Map<String, dynamic> ||
        teams is! Map<String, dynamic>) {
      throw const FormatException(
        'Estructura de detalle de partido inválida: faltan fixture, league o teams.',
      );
    }

    final status = fixture['status'] as Map<String, dynamic>?;
    final venue = fixture['venue'] as Map<String, dynamic>?;
    final home = teams['home'] as Map<String, dynamic>?;
    final away = teams['away'] as Map<String, dynamic>?;
    final goalsMap = goals is Map<String, dynamic> ? goals : null;

    final rawDate = fixture['date'] as String?;
    final fixtureId = fixture['id'] as int?;

    if (rawDate == null || fixtureId == null) {
      throw const FormatException(
        'Campos obligatorios faltantes en el detalle del partido (id o date).',
      );
    }

    return MatchDetailModel(
      id: fixtureId,
      kickoffDateTime: DateTime.parse(rawDate),
      statusShort: (status?['short'] as String?) ?? 'NS',
      statusLong: (status?['long'] as String?) ?? 'Not Started',
      elapsedMinutes: status?['elapsed'] as int?,
      leagueName: (league['name'] as String?) ?? 'Liga sin nombre',
      leagueCountry: (league['country'] as String?) ?? 'Internacional',
      leagueLogo: league['logo'] as String?,
      round: league['round'] as String?,
      venueName: venue?['name'] as String?,
      venueCity: venue?['city'] as String?,
      homeTeamName: (home?['name'] as String?) ?? 'Local',
      homeTeamLogo: home?['logo'] as String?,
      awayTeamName: (away?['name'] as String?) ?? 'Visitante',
      awayTeamLogo: away?['logo'] as String?,
      homeGoals: (goalsMap?['home'] as num?)?.toInt(),
      awayGoals: (goalsMap?['away'] as num?)?.toInt(),
    );
  }

  MatchDetail toEntity() {
    return MatchDetail(
      id: id,
      kickoffDateTime: kickoffDateTime,
      statusShort: statusShort,
      statusLong: statusLong,
      elapsedMinutes: elapsedMinutes,
      leagueName: leagueName,
      leagueCountry: leagueCountry,
      leagueLogo: leagueLogo,
      round: round,
      venueName: venueName,
      venueCity: venueCity,
      homeTeamName: homeTeamName,
      homeTeamLogo: homeTeamLogo,
      awayTeamName: awayTeamName,
      awayTeamLogo: awayTeamLogo,
      homeGoals: homeGoals,
      awayGoals: awayGoals,
    );
  }
}
