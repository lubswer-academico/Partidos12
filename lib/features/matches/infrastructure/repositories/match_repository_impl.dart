import 'package:partidos14/features/matches/domain/entities/match_summary.dart';
import 'package:partidos14/features/matches/domain/repositories/match_repository.dart';
import 'package:partidos14/features/matches/infrastructure/services/match_api_service.dart';
import 'package:partidos14/shared/errors/dio_error_mapper.dart';

/// Implementación concreta de [MatchRepository] usando [MatchApiService].
class MatchRepositoryImpl implements MatchRepository {
  const MatchRepositoryImpl(this._apiService);

  final MatchApiService _apiService;

  @override
  Future<List<MatchSummary>> getMatchesByDate(DateTime date) async {
    try {
      final models = await _apiService.fetchMatchesByDate(date);
      return models.map((model) => model.toEntity()).toList();
    } catch (error, stackTrace) {
      throw DioErrorMapper.mapAndLog(
        error,
        source: 'MatchRepositoryImpl.getMatchesByDate',
        stackTrace: stackTrace,
      );
    }
  }
}
