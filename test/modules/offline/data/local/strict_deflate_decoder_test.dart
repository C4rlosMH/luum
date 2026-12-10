import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:luum_strict_deflate/strict_deflate.dart';
import 'package:flutter_test/flutter_test.dart';

Stream<Uint8List> blocks(Uint8List raw, [int size = 4096]) async* {
  for (var i = 0; i < raw.length; i += size) {
    final end = i + size < raw.length ? i + size : raw.length;
    yield Uint8List.sublistView(raw, i, end);
  }
}

void main() {
  const decoder = StrictDeflateDecoder();
  final cases = jsonDecode(
    File('test/fixtures/strict_deflate_raw.json').readAsStringSync(),
  ) as List<dynamic>;
  for (final item in cases) {
    final row = item as Map<String, dynamic>;
    test(row['id'] as String, () async {
      final raw = base64Decode(row['raw'] as String);
      final chunks = <Uint8List>[];
      final task = decoder.decode(
        blocks(raw),
        compressedBytes: raw.length,
        uncompressedBytes: row['outputBytes'] as int,
        onOutput: chunks.add,
      );
      if (row['accept'] as bool) {
        await task;
        expect(chunks.every((chunk) => chunk.length <= 8192), isTrue);
        expect(
          chunks.expand((chunk) => chunk),
          orderedEquals(base64Decode(row['output'] as String)),
        );
      } else {
        await expectLater(task, throwsA(isA<StrictDeflateFailure>()));
      }
    });
  }
  final raw = Uint8List.fromList([0x4b, 0x4c, 0x4a, 0x06, 0x00]);
  test('one byte input chunks', () async {
    final result = BytesBuilder();
    await decoder.decode(
      blocks(raw, 1),
      compressedBytes: 5,
      uncompressedBytes: 3,
      onOutput: result.add,
    );
    expect(result.takeBytes(), orderedEquals([97, 98, 99]));
  });
  test('declared input longer than source', () async {
    await expectLater(
      decoder.decode(
        blocks(raw),
        compressedBytes: 6,
        uncompressedBytes: 3,
        onOutput: (_) {},
      ),
      throwsA(isA<StrictDeflateFailure>()),
    );
  });
  test('extra source bytes after DONE', () async {
    await expectLater(
      decoder.decode(
        Stream.fromIterable([raw, Uint8List(1)]),
        compressedBytes: 5,
        uncompressedBytes: 3,
        onOutput: (_) {},
      ),
      throwsA(isA<StrictDeflateFailure>()),
    );
  });
  test('oversized input chunk', () async {
    await expectLater(
      decoder.decode(
        Stream.value(Uint8List(4097)),
        compressedBytes: 4097,
        uncompressedBytes: 3,
        onOutput: (_) {},
      ),
      throwsA(isA<StrictDeflateFailure>()),
    );
  });
  test('consumer failure and subsequent reuse', () async {
    final error = StateError('consumer');
    await expectLater(
      decoder.decode(
        blocks(raw),
        compressedBytes: 5,
        uncompressedBytes: 3,
        onOutput: (_) => throw error,
      ),
      throwsA(same(error)),
    );
    final result = BytesBuilder();
    await decoder.decode(
      blocks(raw),
      compressedBytes: 5,
      uncompressedBytes: 3,
      onOutput: result.add,
    );
    expect(result.takeBytes(), orderedEquals([97, 98, 99]));
  });
  test('invalid declared limits', () async {
    await expectLater(
      decoder.decode(
        blocks(raw),
        compressedBytes: 5,
        uncompressedBytes: 67108865,
        onOutput: (_) {},
      ),
      throwsA(isA<StrictDeflateFailure>()),
    );
  });
}
