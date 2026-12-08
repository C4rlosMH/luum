import 'dart:io';

import 'package:luum/core/config/aura_beh_config.dart';
import 'package:luum/core/diagnostics/backend_health_service.dart';
import 'package:luum/core/network/api_failure.dart';
import 'package:luum/core/network/dio_api_client.dart';

Future<void> main() async {
  DioApiClient? client;

  stdout.writeln('================================');
  stdout.writeln('Lúum - Diagnóstico de Aura beh');
  stdout.writeln('================================');

  try {
    final config = AuraBehConfig.fromEnvironment();

    stdout.writeln('[OK] Configuración válida');

    client = DioApiClient(config);

    final service = BackendHealthService(client);

    final healthWatch = Stopwatch()..start();

    await service.checkHealth();

    healthWatch.stop();

    stdout.writeln('[OK] /health: ${healthWatch.elapsedMilliseconds} ms');

    final readinessWatch = Stopwatch()..start();

    final readiness = await service.checkReadiness();

    readinessWatch.stop();

    if (readiness == BackendReadiness.unavailable) {
      stderr.writeln('[ERROR] Backend no disponible: HTTP 503');
      exitCode = 1;
      return;
    }

    stdout.writeln('[OK] /ready: ${readinessWatch.elapsedMilliseconds} ms');

    stdout.writeln('--------------------------------');
    stdout.writeln('DIAGNÓSTICO SATISFACTORIO');
  } on FormatException {
    stderr.writeln('[ERROR] Configuración de entorno inválida');
    exitCode = 1;
  } on ApiFailure catch (failure) {
    stderr.writeln('[ERROR] $failure');
    exitCode = 1;
  } finally {
    client?.close();
  }
}
