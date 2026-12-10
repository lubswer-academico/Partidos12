import 'package:partidos14/features/matches/domain/entities/league_matches_group.dart';
import 'package:partidos14/features/matches/domain/repositories/match_repository.dart';
import 'package:partidos14/features/matches/domain/services/match_grouping_service.dart';

/// Caso de uso: obtener los partidos de una fecha específica agrupados por liga.
class GetMatchesByDateUseCase {
  const GetMatchesByDateUseCase({
    required MatchRepository repository,
    MatchGroupingService groupingService = const MatchGroupingService(),
  }) : _repository = repository,
       _groupingService = groupingService;

  final MatchRepository _repository;
  final MatchGroupingService _groupingService;

  Future<List<LeagueMatchesGroup>> call(DateTime date) async {
    final matches = await _repository.getMatchesByDate(date);
    return _groupingService.groupByLeague(matches);
  }
}
