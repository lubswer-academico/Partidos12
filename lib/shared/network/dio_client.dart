import 'package:dio/dio.dart';
import 'package:partidos14/shared/constants/api_constants.dart';
import 'package:partidos14/shared/network/api_key_interceptor.dart';

/// Fábrica centralizada del cliente [Dio] configurado para API-Football v3.
abstract final class DioClient {
  static Dio create({String? apiKey}) {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: ApiConstants.connectTimeout,
        receiveTimeout: ApiConstants.receiveTimeout,
        sendTimeout: ApiConstants.sendTimeout,
        headers: const <String, String>{
          'Accept': 'application/json',
        },
      ),
    );

    dio.interceptors.add(ApiKeyInterceptor(apiKey: apiKey));
    return dio;
  }
}
