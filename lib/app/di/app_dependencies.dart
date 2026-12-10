import 'package:dio/dio.dart';
import 'package:partidos14/features/match_detail/application/get_match_detail_by_id_usecase.dart';
import 'package:partidos14/features/match_detail/domain/repositories/match_detail_repository.dart';
import 'package:partidos14/features/match_detail/infrastructure/repositories/match_detail_repository_impl.dart';
import 'package:partidos14/features/match_detail/infrastructure/services/match_detail_api_service.dart';
import 'package:partidos14/features/matches/application/get_matches_by_date_usecase.dart';
import 'package:partidos14/features/matches/domain/repositories/match_repository.dart';
import 'package:partidos14/features/matches/domain/services/match_grouping_service.dart';
import 'package:partidos14/features/matches/infrastructure/repositories/match_repository_impl.dart';
import 'package:partidos14/features/matches/infrastructure/services/match_api_service.dart';
import 'package:partidos14/shared/network/dio_client.dart';

/// Contenedor simple de inyección de dependencias de la aplicación.
class AppDependencies {
  AppDependencies._({
    required this.dio,
    required this.getMatchesByDateUseCase,
    required this.getMatchDetailByIdUseCase,
  });

  factory AppDependencies.create() {
    final dio = DioClient.create();

    // Feature: matches
    final matchApiService = MatchApiService(dio);
    final MatchRepository matchRepository = MatchRepositoryImpl(matchApiService);
    const groupingService = MatchGroupingService();
    final getMatchesByDateUseCase = GetMatchesByDateUseCase(
      repository: matchRepository,
      groupingService: groupingService,
    );

    // Feature: match_detail
    final matchDetailApiService = MatchDetailApiService(dio);
    final MatchDetailRepository matchDetailRepository =
        MatchDetailRepositoryImpl(matchDetailApiService);
    final getMatchDetailByIdUseCase = GetMatchDetailByIdUseCase(
      repository: matchDetailRepository,
    );

    return AppDependencies._(
      dio: dio,
      getMatchesByDateUseCase: getMatchesByDateUseCase,
      getMatchDetailByIdUseCase: getMatchDetailByIdUseCase,
    );
  }

  final Dio dio;
  final GetMatchesByDateUseCase getMatchesByDateUseCase;
  final GetMatchDetailByIdUseCase getMatchDetailByIdUseCase;
}
