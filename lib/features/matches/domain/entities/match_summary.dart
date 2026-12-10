/// Entidad pura de dominio que representa un partido programado o disputado.
class MatchSummary {
  const MatchSummary({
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

  /// Fecha y hora de inicio con información de zona horaria (UTC / offset).
  /// La presentación la convierte a la hora local del dispositivo.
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

  static const Set<String> _notStartedStatuses = <String>{
    'TBD',
    'NS',
    'PST',
    'CANC',
    'ABD',
  };

  static const Set<String> _liveStatuses = <String>{
    '1H',
    'HT',
    '2H',
    'ET',
    'BT',
    'P',
    'INT',
    'LIVE',
  };

  /// Indica si el partido ya comenzó (o finalizó) y tiene marcador disponible.
  bool get hasStarted =>
      !_notStartedStatuses.contains(statusShort.toUpperCase()) &&
      homeGoals != null &&
      awayGoals != null;

  /// Indica si el encuentro se está jugando actualmente.
  bool get isLive => _liveStatuses.contains(statusShort.toUpperCase());
}
