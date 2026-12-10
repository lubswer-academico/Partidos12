import 'package:partidos14/features/match_detail/domain/entities/match_detail.dart';

/// Contrato de repositorio del feature `match_detail`.
abstract interface class MatchDetailRepository {
  /// Consulta el detalle completo de un partido por su [matchId].
  Future<MatchDetail> getMatchDetailById(int matchId);
}
