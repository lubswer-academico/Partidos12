/// Entidad pura de dominio con el detalle completo de un partido.
class MatchDetail {
  const MatchDetail({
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

  static const List<String> _knockoutKeywords = <String>[
    'final',
    'semi-final',
    'semifinal',
    'quarter-final',
    'quarterfinal',
    'round of',
    'knockout',
    'play-off',
    'playoff',
    '3rd place',
    'third place',
    'preliminary',
    'eliminat',
    'octavos',
    'cuartos',
  ];

  bool get hasStarted =>
      !_notStartedStatuses.contains(statusShort.toUpperCase()) &&
      homeGoals != null &&
      awayGoals != null;

  bool get isLive => _liveStatuses.contains(statusShort.toUpperCase());

  /// Devuelve la jornada solo si aplica (excluye valores vacíos y fases
  /// eliminatorias sin jornadas).
  String? get matchday {
    final raw = round?.trim();
    if (raw == null || raw.isEmpty) return null;

    final lower = raw.toLowerCase();
    for (final keyword in _knockoutKeywords) {
      if (lower.contains(keyword)) return null;
    }

    return raw;
  }

  /// Nombre del estadio (con ciudad si está disponible), o `null` si no existe.
  String? get venueDisplay {
    final name = venueName?.trim();
    if (name == null || name.isEmpty) return null;

    final city = venueCity?.trim();
    if (city != null && city.isNotEmpty) {
      return '$name, $city';
    }
    return name;
  }
}
