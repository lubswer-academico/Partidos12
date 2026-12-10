import 'package:partidos14/features/matches/domain/entities/match_summary.dart';

/// Contrato de repositorio del feature `matches`.
abstract interface class MatchRepository {
  /// Obtiene todos los partidos programados o disputados para una [date] dada.
  Future<List<MatchSummary>> getMatchesByDate(DateTime date);
}
