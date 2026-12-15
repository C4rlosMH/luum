import 'dart:convert';
import 'dart:typed_data';
import 'dart:io';

import 'package:dio/dio.dart';

import '../config/aura_beh_config.dart';
import 'api_client.dart';
import 'api_failure.dart';
import 'binary_api_client.dart';
import 'binary_cancellation.dart';
import 'private_json_api_client.dart';

/// Implementación HTTP basada en Dio.
final class DioApiClient
    implements ApiClient, BinaryApiClient, PrivateJsonApiClient {
  final AuraBehConfig _config;
  final Dio _dio;
  final Set<CancelToken> _binaryRequests = {};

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
    final uri = _requestUri(path, query: query, allowPlainDiagnostic: true);

    try {
      final response = await _dio.getUri<String>(uri);

      final status = _requireSuccess(response.statusCode);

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

  // Private requests never use plain HTTP, query credentials, or redirects.
  @override
  Future<Object?> requestPrivateJson(
    String path, {
    required PrivateJsonMethod method,
    required int expectedStatus,
    Map<String, Object?>? body,
    String? bearer,
  }) async {
    final uri = _requestUri(path);
    if (expectedStatus < 200 ||
        expectedStatus >= 300 ||
        (method == PrivateJsonMethod.get && body != null)) {
      throw ArgumentError('Contrato privado no válido.');
    }
    if (bearer != null &&
        (bearer.length != 64 || !RegExp(r'^[a-f0-9]{64}$').hasMatch(bearer))) {
      throw const ApiFailure.security();
    }
    final encoded = body == null ? null : jsonEncode(body);
    // Only authenticated sync writes need the larger durable queue budget.
    final maxBodyBytes =
        path == '/api/v1/me/sync' &&
            method == PrivateJsonMethod.post &&
            bearer != null
        ? 65536
        : 4096;
    if (encoded != null && utf8.encode(encoded).length > maxBodyBytes) {
      throw ApiFailure.fromHttpStatus(400);
    }
    final cancel = CancelToken();
    _binaryRequests.add(cancel);
    try {
      final response = await _dio.requestUri<ResponseBody>(
        uri,
        data: encoded,
        cancelToken: cancel,
        options: Options(
          method: method == PrivateJsonMethod.get ? 'GET' : 'POST',
          responseType: ResponseType.stream,
          followRedirects: false,
          headers: {
            'Accept': 'application/json',
            if (encoded != null) 'Content-Type': 'application/json',
            if (bearer != null) 'Authorization': 'Bearer $bearer',
          },
        ),
      );
      final status = _requireSuccess(response.statusCode);
      if (status != expectedStatus) {
        throw const ApiFailure.invalidResponse();
      }
      final stream = response.data;
      if (stream == null) {
        if (status == 204) {
          return null;
        }
        throw const ApiFailure.invalidResponse();
      }
      if (status != 204) {
        final types = response.headers[Headers.contentTypeHeader];
        if (types == null ||
            types.length != 1 ||
            types.single.split(';').first.trim().toLowerCase() !=
                'application/json') {
          throw const ApiFailure.invalidResponse();
        }
      }
      final bytes = BytesBuilder(copy: false);
      await for (final chunk in _mapBinaryBody(stream.stream)) {
        if (chunk.length > 16384 - bytes.length ||
            status == 204 && chunk.isNotEmpty) {
          throw const ApiFailure.invalidResponse();
        }
        bytes.add(chunk);
      }
      if (status == 204) {
        return null;
      }
      try {
        return jsonDecode(utf8.decode(bytes.takeBytes()));
      } on FormatException {
        throw const ApiFailure.invalidResponse();
      }
    } on DioException catch (error) {
      throw _mapFailure(error);
    } finally {
      if (!cancel.isCancelled) cancel.cancel();
      _binaryRequests.remove(cancel);
    }
  }

  Uri _requestUri(
    String path, {
    Map<String, String> query = const {},
    bool allowPlainDiagnostic = false,
  }) {
    final match = _validPath.matchAsPrefix(path);

    if (match == null || match.end != path.length) {
      throw ArgumentError('La ruta de la API no es válida.');
    }

    // HTTP sin cifrado queda limitado al diagnóstico.
    if (_config.baseUri.scheme == 'http' &&
        (!allowPlainDiagnostic ||
            (path != '/health' && path != '/ready') ||
            query.isNotEmpty)) {
      throw const ApiFailure.security();
    }

    return _config.baseUri.replace(
      path: path,
      queryParameters: query.isEmpty ? null : query,
    );
  }

  int _requireSuccess(int? status) {
    if (status == null || status < 100 || status > 599) {
      throw const ApiFailure.invalidResponse();
    }
    if (status < 200 || status >= 300) {
      throw ApiFailure.fromHttpStatus(status);
    }
    return status;
  }

  @override
  Future<T> consumeBinary<T>(
    String path, {
    required BinaryResponseConsumer<T> consume,
    BinaryCancellation? cancellation,
  }) async {
    final uri = _requestUri(path);
    cancellation?.throwIfCancelled();
    final token = CancelToken();
    final detach = cancellation?.listen(() {
      if (!token.isCancelled) token.cancel();
    });
    _binaryRequests.add(token);
    try {
      final Response<ResponseBody> response;
      try {
        response = await _dio.getUri<ResponseBody>(
          uri,
          cancelToken: token,
          options: Options(
            responseType: ResponseType.stream,
            headers: {
              'Accept': 'application/zip',
              'Accept-Encoding': 'identity',
            },
          ),
        );
      } on DioException catch (error) {
        throw _mapFailure(error);
      }
      cancellation?.throwIfCancelled();
      final status = _requireSuccess(response.statusCode);
      final body = response.data;
      if (status != 200 || body == null) {
        throw const ApiFailure.invalidResponse();
      }
      final headers = Map<String, List<String>>.unmodifiable({
        for (final entry in response.headers.map.entries)
          entry.key: List<String>.unmodifiable(entry.value),
      });
      // El consumidor debe terminar dentro de esta operación, nunca retener
      // el stream. No capturar sus errores de almacenamiento o dominio.
      final result = await consume(headers, _mapBinaryBody(body.stream));
      cancellation?.throwIfCancelled();
      return result;
    } on ApiFailure {
      cancellation?.throwIfCancelled();
      rethrow;
    } finally {
      // También libera respuestas rechazadas antes de leer el cuerpo y
      // consumidores que terminan de forma anticipada.
      detach?.call();
      if (!token.isCancelled) token.cancel();
      _binaryRequests.remove(token);
    }
  }

  Stream<Uint8List> _mapBinaryBody(Stream<Uint8List> body) async* {
    try {
      await for (final chunk in body) {
        yield chunk;
      }
    } on DioException catch (error) {
      throw _mapFailure(error);
    } on TlsException {
      throw const ApiFailure.security();
    } on SocketException {
      throw const ApiFailure.connection();
    } on HttpException {
      throw const ApiFailure.connection();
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
    for (final token in _binaryRequests.toList()) {
      if (!token.isCancelled) token.cancel();
    }
    _dio.close(force: true);
  }
}
