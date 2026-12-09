import 'dart:typed_data';

import 'binary_cancellation.dart';

/// Consumidor de un cuerpo HTTP binario durante una operación acotada.
/// Debe esperar la lectura y no conservar el stream fuera del callback.
typedef BinaryResponseConsumer<T> = Future<T> Function(
  Map<String, List<String>> headers,
  Stream<Uint8List> body,
);

/// Capacidad binaria independiente del contrato JSON de ApiClient.
/// Requiere HTTPS y estado 200; el cuerpo no se acumula en memoria.
abstract interface class BinaryApiClient {
  Future<T> consumeBinary<T>(
    String path, {
    required BinaryResponseConsumer<T> consume,
    BinaryCancellation? cancellation,
  });
}
