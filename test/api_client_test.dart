import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';

const _experienceJson = {
  'id': 'ac2be599-c76c-4833-b2b2-e2a393e510ab',
  'title': 'Riset',
  'description': 'Merancang eksperimen',
  'category': 'research',
  'thumbnail': null,
  'started_at': '2026-09-01',
  'ended_at': null,
  'star_count': 1,
  'is_starred': false,
  'starred_by_names': 'pengunjung',
};

void main() {
  test('public GET omits authorization and decodes the DRF response', () async {
    final api = ApiClient(
      baseUrl: 'https://portfolio.example/',
      client: MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/api/v1/experiences/');
        expect(request.headers, isNot(contains('authorization')));
        return http.Response(jsonEncode([_experienceJson]), 200);
      }),
    );

    final entry = (await api.getExperiences()).single;
    expect(entry.id, _experienceJson['id']);
    expect(entry.startedAt, '2026-09-01');
    expect(entry.endedAt, isEmpty);
    expect(entry.thumbnail, isEmpty);
    expect(entry.starCount, 1);
    expect(entry.starredByNames, 'pengunjung');

    final minimal = Experience.fromJson({
      'title': 'Riset',
      'description': 'Merancang eksperimen',
      'category': 'research',
      'started_at': '2026-09-01',
    });
    expect(minimal.id, isNull);
    expect(minimal.endedAt, isEmpty);
    expect(minimal.starCount, 0);
    expect(minimal.isStarred, isFalse);
  });

  test('POST authenticates and omits fields assigned by the server', () async {
    final api = ApiClient(
      client: MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/api/v1/experiences/');
        expect(request.headers['authorization'], 'Token test-token');
        expect(request.headers['content-type'], startsWith('application/json'));
        expect(jsonDecode(request.body), {
          'title': 'Riset',
          'description': 'Merancang eksperimen',
          'category': 'research',
          'thumbnail': '',
          'started_at': '2026-09-01',
          'ended_at': null,
        });
        return http.Response(jsonEncode(_experienceJson), 201);
      }),
    );

    final entry = await api.createExperience(
      Experience.fromJson(_experienceJson),
      token: 'test-token',
    );
    expect(entry.id, _experienceJson['id']);
  });

  for (final status in [400, 401, 403, 500]) {
    test('POST retains HTTP $status and the error response', () async {
      const response = '{"detail":"Request rejected"}';
      final api = ApiClient(
        client: MockClient((_) async => http.Response(response, status)),
      );
      await expectLater(
        api.createExperience(
          Experience.fromJson(_experienceJson),
          token: 'test-token',
        ),
        throwsA(
          isA<ApiException>()
              .having((error) => error.statusCode, 'statusCode', status)
              .having((error) => error.message, 'message', response),
        ),
      );
    });
  }

  test('login stores the issued token and logout revokes it', () async {
    final requests = <String>[];
    final api = ApiClient(
      client: MockClient((request) async {
        expect(request.method, 'POST');
        requests.add(request.url.path);
        if (request.url.path == '/api/v1/auth/token/') {
          expect(jsonDecode(request.body), {
            'username': 'owner',
            'password': 'test-password',
          });
          return http.Response('{"token":"test-token"}', 200);
        }
        expect(request.headers['authorization'], 'Token test-token');
        return http.Response('', 204);
      }),
    );
    final auth = AuthState(api);
    addTearDown(auth.dispose);
    final states = <bool>[];
    auth.addListener(() => states.add(auth.isLoggedIn));

    await auth.login('owner', 'test-password');
    expect(auth.token, 'test-token');
    expect(await auth.logout(), isTrue);
    expect(auth.token, isNull);
    expect(states, [true, false]);
    expect(requests, ['/api/v1/auth/token/', '/api/v1/auth/logout/']);
  });

  test('logout clears local state when the network request fails', () async {
    final api = ApiClient(
      client: MockClient((_) async => throw http.ClientException('Offline')),
    );
    final auth = AuthState(api, initialToken: 'test-token');
    addTearDown(auth.dispose);

    expect(await auth.logout(), isFalse);
    expect(auth.isLoggedIn, isFalse);
  });
}
