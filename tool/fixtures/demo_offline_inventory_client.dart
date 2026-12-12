import 'dart:typed_data';

import 'package:luum/core/network/binary_api_client.dart';
import 'package:luum/core/network/binary_cancellation.dart';
import 'package:luum/core/network/api_client.dart';

/// No network or credentials; returns only the synthetic fixture metadata.
final class DemoOfflineInventoryClient implements ApiClient {
  const DemoOfflineInventoryClient(this.metadata);
  final Map<String, dynamic> metadata;

  @override
  Future<Object?> getJson(
    String path, {
    Map<String, String> query = const {},
  }) async {
    if (path != '/api/v1/offline/packages' ||
        query['system'] != metadata['systemSlug']) {
      throw StateError('Unexpected demo route');
    }
    return [metadata];
  }

  @override
  void close() {}
}

/// Synthetic binary transport. No network, no production credentials.
final class DemoOfflineUpdateClient implements ApiClient, BinaryApiClient {
  DemoOfflineUpdateClient(this.metadata, this.bytes);
  final Map<String, dynamic> metadata;
  final Uint8List bytes;
  @override
  Future<Object?> getJson(
    String path, {
    Map<String, String> query = const {},
  }) => DemoOfflineInventoryClient(metadata).getJson(path, query: query);

  @override
  Future<T> consumeBinary<T>(
    String path, {
    required BinaryResponseConsumer<T> consume,
    BinaryCancellation? cancellation,
  }) async {
    if (path != '/api/v1/offline/packages/${metadata['id']}/download') {
      throw StateError('Unexpected demo binary route');
    }
    Stream<Uint8List> body() async* {
      for (var offset = 0; offset < bytes.length; offset += 512) {
        cancellation?.throwIfCancelled();
        // Visible progress in the demo, not a production network delay.
        await Future<void>.delayed(const Duration(milliseconds: 150));
        cancellation?.throwIfCancelled();
        final end = offset + 512 < bytes.length ? offset + 512 : bytes.length;
        yield Uint8List.sublistView(bytes, offset, end);
      }
    }

    return consume({
      'content-type': ['application/zip'],
      'content-length': [metadata['bytes'] as String],
      'x-content-sha256': [metadata['sha256'] as String],
    }, body());
  }

  @override
  void close() {}
}
