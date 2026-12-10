import 'package:partidos14/features/match_detail/domain/entities/match_detail.dart';
import 'package:partidos14/features/match_detail/domain/repositories/match_detail_repository.dart';
import 'package:partidos14/features/match_detail/infrastructure/services/match_detail_api_service.dart';
import 'package:partidos14/shared/errors/dio_error_mapper.dart';

/// Implementación concreta de [MatchDetailRepository] usando [MatchDetailApiService].
class MatchDetailRepositoryImpl implements MatchDetailRepository {
  const MatchDetailRepositoryImpl(this._apiService);

  final MatchDetailApiService _apiService;

  @override
  Future<MatchDetail> getMatchDetailById(int matchId) async {
    try {
      final model = await _apiService.fetchMatchDetailById(matchId);
      return model.toEntity();
    } catch (error, stackTrace) {
      throw DioErrorMapper.mapAndLog(
        error,
        source: 'MatchDetailRepositoryImpl.getMatchDetailById',
        stackTrace: stackTrace,
      );
    }
  }
}
