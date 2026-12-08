import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';

import '../config/aura_beh_config.dart';
import 'api_client.dart';
import 'api_failure.dart';

/// Implementación HTTP basada en Dio.
final class DioApiClient implements ApiClient {
  final AuraBehConfig _config;
  final Dio _dio;

  static final _validPath = RegExp(r'^/[a-zA-Z0-9_-]+(?:/[a-zA-Z0-9_-]+)*$');

  DioApiClient(AuraBehConfig config, {HttpClientAdapter? adapter})
    : _config = config,
      _dio = Dio(
        BaseOptions(
          baseUrl: config.baseUri.toString(),
          connectTimeout: AuraBehConfig.connectTimeout,
          receiveTimeout: AuraBehConfig.receiveTimeout,
          sendTimeout: AuraBehConfig.receiveTimeout,
          followRedirects: false,
          responseType: ResponseType.plain,
          validateStatus: (_) => true,
          headers: {'Accept': 'application/json'},
        ),
      ) {
    if (adapter != null) {
      _dio.httpClientAdapter = adapter;
    }
  }

  @override
  Future<Object?> getJson(
    String path, {
    Map<String, String> query = const {},
  }) async {
    final match = _validPath.matchAsPrefix(path);

    if (match == null || match.end != path.length) {
      throw ArgumentError('La ruta de la API no es válida.');
    }

    // HTTP sin cifrado queda limitado al diagnóstico.
    if (_config.baseUri.scheme == 'http' &&
        ((path != '/health' && path != '/ready') || query.isNotEmpty)) {
      throw const ApiFailure.security();
    }

    final uri = _config.baseUri.replace(
      path: path,
      queryParameters: query.isEmpty ? null : query,
    );

    try {
      final response = await _dio.getUri<String>(uri);

      final status = response.statusCode;

      if (status == null || status < 100 || status > 599) {
        throw const ApiFailure.invalidResponse();
      }

      if (status < 200 || status >= 300) {
        throw ApiFailure.fromHttpStatus(status);
      }

      if (status == 204) {
        return null;
      }

      final body = response.data;

      if (body == null || body.trim().isEmpty) {
        throw const ApiFailure.invalidResponse();
      }

      try {
        return jsonDecode(body);
      } on FormatException {
        throw const ApiFailure.invalidResponse();
      }
    } on DioException catch (error) {
      throw _mapFailure(error);
    }
  }

  ApiFailure _mapFailure(DioException error) {
    if (error.error is TlsException) {
      return const ApiFailure.security();
    }

    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.transformTimeout => const ApiFailure.timeout(),

      DioExceptionType.connectionError => const ApiFailure.connection(),

      DioExceptionType.badCertificate => const ApiFailure.security(),

      DioExceptionType.cancel => const ApiFailure.cancelled(),

      DioExceptionType.badResponse => _responseFailure(
        error.response?.statusCode,
      ),

      DioExceptionType.unknown => const ApiFailure.unexpectedTransport(),
    };
  }

  ApiFailure _responseFailure(int? status) {
    if (status == null ||
        status < 100 ||
        status > 599 ||
        (status >= 200 && status < 300)) {
      return const ApiFailure.invalidResponse();
    }

    return ApiFailure.fromHttpStatus(status);
  }

  @override
  void close() {
    _dio.close(force: true);
  }
}
