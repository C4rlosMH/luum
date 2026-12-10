import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/network/api_failure.dart';
import 'package:luum/core/network/private_json_api_client.dart';
import 'package:luum/modules/itineraries/data/models/itinerary_detail_codec.dart';
import 'package:luum/modules/itineraries/data/repositories/remote_itinerary_repository.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_detail.dart';
import 'package:luum/modules/itineraries/presentation/controllers/itinerary_detail_controller.dart';

const trip = '00000000-0000-4000-8000-000000000080';
const station = '00000000-0000-4000-8000-000000000082';
const first = '00000000-0000-4000-8000-000000000081';
const second = '00000000-0000-4000-8000-000000000083';
Map<String, Object?> stop(String id, {String? date = '2026-12-11'}) => {
  'id': id,
  'stationId': station,
  'poiId': null,
  'eventId': null,
  'eventDateId': null,
  'visitDate': date,
  'notes': 'Prueba',
  'version': '1',
};
Map<String, Object?> payload(List<Object?> stops) => {
  'id': trip,
  'name': 'Viaje',
  'startDate': '2026-12-10',
  'endDate': '2026-12-12',
  'version': '9223372036854775807',
  'stops': stops,
};

final class FakeClient implements PrivateJsonApiClient {
  Object? result = payload([stop(first)]);
  @override
  Future<Object?> requestPrivateJson(
    String path, {
    required PrivateJsonMethod method,
    required int expectedStatus,
    Map<String, Object?>? body,
    String? bearer,
  }) async {
    expect(path, '/api/v1/me/itineraries/$trip');
    expect(method, PrivateJsonMethod.get);
    expect(expectedStatus, 200);
    expect(body, isNull);
    expect(bearer, 'token');
    return result;
  }
}

void main() {
  test('respeta orden del servidor y versiones exactas', () {
    final detail = ItineraryDetailCodec.decode(
      payload([stop(second), stop(first)]),
      trip,
    );
    expect(detail.stops.map((s) => s.id), [second, first]);
    expect(detail.summary.version, '9223372036854775807');
    expect(ItineraryDetailCodec.decode(payload([]), trip).stops, isEmpty);
  });
  test(
    'rechaza duplicados, fecha fuera de rango, identidad y campos faltantes',
    () {
      for (final rows in [
        [stop(first), stop(first)],
        [stop(first, date: '2026-12-13')],
        [
          {'id': first},
        ],
      ]) {
        expect(
          () => ItineraryDetailCodec.decode(payload(rows), trip),
          throwsFormatException,
        );
      }
      expect(
        () => ItineraryDetailCodec.decode(payload([]), first),
        throwsFormatException,
      );
    },
  );
  test('repositorio respeta ruta y rechaza identidad distinta', () async {
    final client = FakeClient();
    final remote = RemoteItineraryRepository(client);
    expect((await remote.detail('token', trip)).stops.single.id, first);
    client.result = payload([])..['id'] = first;
    await expectLater(remote.detail('token', trip), throwsA(isA<ApiFailure>()));
    await expectLater(remote.detail('token', '../x'), throwsArgumentError);
  });
  test('controlador no expone detalle después de cerrar pantalla', () async {
    final response = Completer<ItineraryDetail>();
    final controller = ItineraryDetailController((id) => response.future, trip);
    final running = controller.load();
    controller.dispose();
    response.complete(ItineraryDetailCodec.decode(payload([]), trip));
    await running;
    expect(controller.detail, isNull);
  });
  test('controlador permite reintentar tras fallo', () async {
    var calls = 0;
    final controller = ItineraryDetailController((id) async {
      if (++calls == 1) {
        throw StateError('Sin conexión');
      }
      return ItineraryDetailCodec.decode(payload([stop(first)]), id);
    }, trip);
    addTearDown(controller.dispose);
    await controller.load();
    expect(controller.message, isNotNull);
    await controller.load();
    expect(controller.message, isNull);
    expect(controller.detail!.stops.single.id, first);
  });
}
