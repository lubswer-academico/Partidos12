import 'package:dio/dio.dart';
import 'package:partidos14/features/matches/infrastructure/models/match_summary_model.dart';
import 'package:partidos14/shared/constants/api_constants.dart';
import 'package:partidos14/shared/errors/api_error_type.dart';
import 'package:partidos14/shared/errors/dio_error_mapper.dart';
import 'package:partidos14/shared/errors/exceptions.dart';
import 'package:partidos14/shared/utils/date_formatter.dart';

/// Servicio de infraestructura que consume `/fixtures` en API-Football con Dio.
class MatchApiService {
  const MatchApiService(this._dio);

  final Dio _dio;

  Future<List<MatchSummaryModel>> fetchMatchesByDate(DateTime date) async {
    final formattedDate = DateFormatter.toApiDate(date);

    final response = await _dio.get<dynamic>(
      ApiConstants.fixturesEndpoint,
      queryParameters: <String, dynamic>{
        'date': formattedDate,
      },
    );

    final body = DioErrorMapper.validateApiFootballResponse(
      response.data,
      statusCode: response.statusCode,
    );

    final rawList = body['response'] as List<dynamic>;

    try {
      return rawList
          .map(
            (item) => MatchSummaryModel.fromJson(
              item as Map<String, dynamic>,
            ),
          )
          .toList();
    } catch (error, stackTrace) {
      throw ApiException(
        type: ApiErrorType.invalidResponse,
        statusCode: response.statusCode,
        userMessage:
            'No pudimos interpretar la lista de partidos recibida del servidor.',
        technicalMessage: 'Error parseando MatchSummaryModel: $error',
        rawError: error,
        stackTrace: stackTrace,
      );
    }
  }
}
