import 'dart:io';
import 'dart:isolate';

import 'package:crypto/crypto.dart';

/// Content-addressed QA fixture only. No download or production installation.
abstract final class QaSatelliteBasemap {
  static const maxBytes = 32 * 1024 * 1024;

  static Future<File> openInWorker(Directory support, String expected) =>
      Isolate.run(() => open(support, expected));

  static Future<File> open(Directory support, String expected) async {
    if (expected.length != 64 ||
        !RegExp(r'^[a-f0-9]{64}$').hasMatch(expected)) {
      throw const FormatException('Identidad ráster QA inválida.');
    }
    final file = File.fromUri(
      support.uri.resolve('qa-raster-$expected.mbtiles'),
    );
    if (await FileSystemEntity.type(file.path, followLinks: false) !=
        FileSystemEntityType.file) {
      throw const FormatException('Archivo ráster QA no disponible.');
    }
    final size = await file.length();
    if (size <= 0 ||
        size > maxBytes ||
        (await sha256.bind(file.openRead()).single).toString() != expected) {
      throw const FormatException('Integridad ráster QA incorrecta.');
    }
    return file;
  }
}
