import 'package:partidos14/features/match_detail/domain/entities/match_detail.dart';
import 'package:partidos14/features/match_detail/domain/repositories/match_detail_repository.dart';

/// Caso de uso: consultar el detalle completo de un partido por su ID.
class GetMatchDetailByIdUseCase {
  const GetMatchDetailByIdUseCase({
    required MatchDetailRepository repository,
  }) : _repository = repository;

  final MatchDetailRepository _repository;

  Future<MatchDetail> call(int matchId) {
    return _repository.getMatchDetailById(matchId);
  }
}
