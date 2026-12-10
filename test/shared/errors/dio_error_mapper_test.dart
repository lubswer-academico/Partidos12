import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:partidos14/shared/errors/api_error_type.dart';
import 'package:partidos14/shared/errors/dio_error_mapper.dart';

void main() {
  group('DioErrorMapper', () {
    test('mapea error de conexión de red sin código HTTP', () {
      final dioError = DioException(
        requestOptions: RequestOptions(path: '/fixtures'),
        type: DioExceptionType.connectionError,
        message: 'Failed host lookup',
      );

      final failure = DioErrorMapper.mapAndLog(
        dioError,
        source: 'DioErrorMapperTest',
      );

      expect(failure.type, ApiErrorType.network);
      expect(failure.statusCode, isNull);
      expect(failure.technicalSummary, 'Tipo: NETWORK_ERROR');
      expect(failure.userMessage, contains('conexión'));
    });

    test('mapea HTTP 429 como créditos agotados con código de estado', () {
      final requestOptions = RequestOptions(path: '/fixtures');
      final dioError = DioException(
        requestOptions: requestOptions,
        type: DioExceptionType.badResponse,
        response: Response<dynamic>(
          requestOptions: requestOptions,
          statusCode: 429,
          data: {'message': 'Too many requests'},
        ),
      );

      final failure = DioErrorMapper.mapAndLog(
        dioError,
        source: 'DioErrorMapperTest',
      );

      expect(failure.type, ApiErrorType.quotaExceeded);
      expect(failure.statusCode, 429);
      expect(
        failure.technicalSummary,
        'Tipo: QUOTA_EXCEEDED · Código HTTP: 429',
      );
    });

    test('detecta créditos agotados en JSON HTTP 200 de API-Football', () {
      expect(
        () => DioErrorMapper.validateApiFootballResponse(
          {
            'errors': {
              'requests': 'You have reached the request limit for the day.',
            },
            'response': <dynamic>[],
          },
          statusCode: 200,
        ),
        throwsA(
          predicate(
            (e) {
              final failure = DioErrorMapper.mapAndLog(
                e!,
                source: 'DioErrorMapperTest',
              );
              return failure.type == ApiErrorType.quotaExceeded &&
                  failure.statusCode == 200;
            },
          ),
        ),
      );
    });

    test('detecta respuesta inválida cuando no es un JSON Map o falta response', () {
      expect(
        () => DioErrorMapper.validateApiFootballResponse(
          '<html>Error</html>',
          statusCode: 200,
        ),
        throwsA(
          predicate(
            (e) {
              final failure = DioErrorMapper.mapAndLog(
                e!,
                source: 'DioErrorMapperTest',
              );
              return failure.type == ApiErrorType.invalidResponse &&
                  failure.statusCode == 200;
            },
          ),
        ),
      );
    });
  });
}
