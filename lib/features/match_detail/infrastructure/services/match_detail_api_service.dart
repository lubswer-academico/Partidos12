import 'package:dio/dio.dart';
import 'package:partidos14/features/match_detail/infrastructure/models/match_detail_model.dart';
import 'package:partidos14/shared/constants/api_constants.dart';
import 'package:partidos14/shared/errors/api_error_type.dart';
import 'package:partidos14/shared/errors/dio_error_mapper.dart';
import 'package:partidos14/shared/errors/exceptions.dart';

/// Servicio de infraestructura que consulta `/fixtures?id=<id>` con Dio.
class MatchDetailApiService {
  const MatchDetailApiService(this._dio);

  final Dio _dio;

  Future<MatchDetailModel> fetchMatchDetailById(int matchId) async {
    final response = await _dio.get<dynamic>(
      ApiConstants.fixturesEndpoint,
      queryParameters: <String, dynamic>{
        'id': matchId,
      },
    );

    final body = DioErrorMapper.validateApiFootballResponse(
      response.data,
      statusCode: response.statusCode,
    );

    final rawList = body['response'] as List<dynamic>;
    if (rawList.isEmpty) {
      throw ApiException(
        type: ApiErrorType.invalidResponse,
        statusCode: response.statusCode,
        userMessage: 'No encontramos información disponible para este partido.',
        technicalMessage:
            'API-Football devolvió response[] vacío para fixture id=$matchId.',
      );
    }

    try {
      return MatchDetailModel.fromJson(
        rawList.first as Map<String, dynamic>,
      );
    } catch (error, stackTrace) {
      throw ApiException(
        type: ApiErrorType.invalidResponse,
        statusCode: response.statusCode,
        userMessage:
            'No pudimos interpretar el detalle del partido recibido del servidor.',
        technicalMessage: 'Error parseando MatchDetailModel (id=$matchId): $error',
        rawError: error,
        stackTrace: stackTrace,
      );
    }
  }
}
