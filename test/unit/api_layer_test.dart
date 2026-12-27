import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:petcare_flutter/core/api/api_client.dart';
import 'package:petcare_flutter/core/api/session_events.dart';
import 'package:petcare_flutter/core/exceptions/api_exception.dart';
import 'package:petcare_flutter/core/storage/catalogue_cache.dart';
import 'package:petcare_flutter/core/storage/token_storage.dart';
import 'package:petcare_flutter/features/clinics/repository/api_clinics_repository.dart';
import 'package:petcare_flutter/features/pets/repository/api_pets_repository.dart';
import 'package:petcare_flutter/features/transport/model/transport_request.dart';
import 'package:petcare_flutter/features/transport/repository/api_transport_repository.dart';

/// Scripted HTTP layer: no sockets, fully deterministic.
class ScriptedAdapter implements HttpClientAdapter {
  ScriptedAdapter(this.handler);

  ResponseBody Function(RequestOptions options) handler;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody jsonBody(Object data, [int status = 200]) =>
    ResponseBody.fromString(
      jsonEncode(data),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );

void main() {
  late InMemoryTokenStorage tokens;
  late SessionEvents events;
  late ScriptedAdapter adapter;
  late ApiClient api;

  setUp(() {
    tokens = InMemoryTokenStorage(accessToken: 'abc123');
    events = SessionEvents();
    adapter = ScriptedAdapter((_) => jsonBody({'ok': true}));
    final dio = Dio(BaseOptions(baseUrl: 'http://test/api'))
      ..httpClientAdapter = adapter;
    api = ApiClient(tokenStorage: tokens, sessionEvents: events, dio: dio);
  });

  test('adds DRF "Token" header to protected requests only', () async {
    await api.get('/pets/');
    await api.post('/auth/login/', data: {}, auth: false);
    expect(adapter.requests[0].headers['Authorization'], 'Token abc123');
    expect(adapter.requests[1].headers.containsKey('Authorization'), isFalse);
  });

  test('401 clears tokens and emits session expired', () async {
    adapter.handler = (_) => jsonBody({
      'code': 'not_authenticated',
      'detail': 'Invalid token.',
      'fields': {},
    }, 401);
    var expired = 0;
    events.onExpired.listen((_) => expired++);
    await expectLater(
      api.get('/pets/'),
      throwsA(isA<ApiException>().having((e) => e.isUnauthorized, 'u', true)),
    );
    await Future<void>.delayed(Duration.zero);
    expect(await tokens.readAccessToken(), isNull);
    expect(expired, 1);
  });

  test('driver directory, profile and refusal use Django endpoints', () async {
    final repo = ApiTransportRepository(api);
    adapter.handler = (request) {
      if (request.uri.path == '/api/clinics/8/transport-drivers/') {
        return jsonBody([
          {'id': 42, 'vehicle_model': 'Toyota Camry'},
        ]);
      }
      if (request.uri.path == '/api/auth/driver-profile/') {
        if (request.method == 'PATCH') {
          expect(request.data, {'accepting_requests': false});
        }
        return jsonBody({'id': 42});
      }
      expect(request.uri.path, '/api/transport/7/advance/');
      expect(request.data, {'status': 'rejected', 'rejection_reason': 'Busy'});
      return jsonBody({});
    };
    expect((await repo.drivers(8)).single['id'], 42);
    expect((await repo.profile())['id'], 42);
    await repo.saveProfile({'accepting_requests': false});
    await repo.advance(7, 'rejected', reason: 'Busy');
  });

  test('transport sends pickup details and reads paginated status', () async {
    final repo = ApiTransportRepository(api);
    adapter.handler = (request) {
      expect(request.uri.path, '/api/transport/');
      if (request.method == 'POST') {
        expect(request.data, {
          'appointment': 7,
          'driver_id': 9,
          'pickup_address': '15 Abay Ave',
        });
        return jsonBody({'id': 1}, 201);
      }
      expect(request.queryParameters['page'], 2);
      return jsonBody({
        'count': 2,
        'next': null,
        'results': [
          {
            'id': 1,
            'appointment': 7,
            'pickup_address': '15 Abay Ave',
            'return_address': '15 Abay Ave',
            'contact_phone': '',
            'clinic_address': '10 Clinic St',
            'status': 'at_clinic',
            'pet_name': 'Luna',
            'starts_at': '2027-01-15T10:00:00Z',
          },
        ],
      });
    };

    await repo.createRequest(
      const TransportDraft(
        appointmentId: 7,
        details: {'driver_id': 9},
        pickupAddress: '15 Abay Ave',
      ),
    );
    final page = await repo.fetchRequests(2);
    expect(page.page, 2);
    expect(page.hasMore, isFalse);
    expect(page.results.single.statusLabel, 'At clinic');
    expect(page.results.single.petName, 'Luna');
    expect(page.results.single.clinicAddress, '10 Clinic St');
  });

  test(
    'pet photo uses multipart upload and supports clearing the image',
    () async {
      final repo = ApiPetsRepository(api);
      adapter.handler = (request) {
        expect(request.method, 'PATCH');
        expect(request.uri.path, '/api/pets/pet-1/');
        final data = request.data;
        if (data is FormData) {
          expect(data.fields, isEmpty);
          expect(data.files.single.key, 'photo');
          expect(data.files.single.value.filename, 'luna.png');
          expect(data.files.single.value.length, 3);
        } else {
          expect(data, {'photo': null});
        }
        return jsonBody({
          'id': 'pet-1',
          'name': 'Luna',
          'species': 'cat',
          'photo': data is FormData ? '/media/pets/luna.png' : null,
        });
      };
      final updated = await repo.updatePhoto('pet-1', (
        bytes: Uint8List.fromList([1, 2, 3]),
        filename: 'luna.png',
      ));
      expect(updated.photoUrl, 'http://test/media/pets/luna.png');
      expect((await repo.updatePhoto('pet-1', null)).photoUrl, isNull);
    },
  );

  test('clinic catalogue is available when local cache writes fail', () async {
    final cache = FileCatalogueCache(
      directory: () async =>
          throw const FileSystemException('Directory unavailable'),
    );
    final repo = ApiClinicsRepository(api, cache);
    adapter.handler = (_) => jsonBody([
      {'id': 1, 'name': 'Demo Clinic', 'address': 'Street', 'city': 'Almaty'},
    ]);

    final result = await repo.fetchClinics();
    expect(result.data.single.name, 'Demo Clinic');
    expect(result.fromCache, isFalse);
  });

  test('clinic catalogue falls back to the offline cache', () async {
    final cache = MemoryCatalogueCache();
    final repo = ApiClinicsRepository(api, cache);
    adapter.handler = (_) => jsonBody([
      {'id': 1, 'name': 'Demo Clinic', 'address': 'Street', 'city': 'Almaty'},
    ]);
    final online = await repo.fetchClinics();
    expect(online.fromCache, isFalse);

    adapter.handler = (o) =>
        throw DioException.connectionError(requestOptions: o, reason: 'off');
    final offline = await repo.fetchClinics();
    expect(offline.fromCache, isTrue);
    expect(offline.data.single.name, 'Demo Clinic');
  });

  test('clinic details compose clinic + services across pages', () async {
    final repo = ApiClinicsRepository(api, MemoryCatalogueCache());
    adapter.handler = (o) {
      if (o.path == '/clinics/1/') {
        return jsonBody({'id': 1, 'name': 'Demo', 'address': 'A', 'city': 'B'});
      }
      final page = o.queryParameters['page'];
      if (page == 1) {
        return jsonBody({
          'count': 3,
          'next': 'http://test/api/services/?page=2',
          'results': [
            {'id': 1, 'clinic': 1, 'name': 'Checkup', 'price': '5000.00'},
            {'id': 2, 'clinic': 2, 'name': 'Other clinic', 'price': '1.00'},
          ],
        });
      }
      return jsonBody({
        'count': 3,
        'next': null,
        'results': [
          {'id': 3, 'clinic': 1, 'name': 'Vaccination', 'price': '7000.00'},
        ],
      });
    };
    final details = await repo.fetchClinicDetails(1);
    expect(details.clinic.name, 'Demo');
    expect(details.services.map((s) => s.name), ['Checkup', 'Vaccination']);
  });
}
