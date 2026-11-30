import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

const _educationJson = {
  'id': 'ac2be599-c76c-4833-b2b2-e2a393e510ab',
  'institution_name': 'Universitas',
  'degree': null,
  'description': null,
  'started_at': '2024-08-01',
  'ended_at': '2026-06-01',
  'star_count': 2,
  'is_starred': false,
  'starred_by_names': 'reviewer, tester',
};

void main() {
  test(
    'public education GET decodes optional fields and star metadata',
    () async {
      final api = ApiClient(
        client: MockClient((request) async {
          expect(request.method, 'GET');
          expect(request.url.path, '/api/v1/educations/');
          expect(request.headers, isNot(contains('authorization')));
          return http.Response(jsonEncode([_educationJson]), 200);
        }),
      );

      final education = (await api.getEducations()).single;
      expect(education.id, _educationJson['id']);
      expect(education.institutionName, 'Universitas');
      expect(education.startedAt, '2024-08-01');
      expect(education.endedAt, '2026-06-01');
      expect(education.degree, isEmpty);
      expect(education.description, isEmpty);
      expect(education.starCount, 2);
      expect(education.isStarred, isFalse);
      expect(education.starredByNames, 'reviewer, tester');
    },
  );

  test('education POST sends both dates and only writable fields', () async {
    final api = ApiClient(
      client: MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/api/v1/educations/');
        expect(request.headers['authorization'], 'Token education-token');
        expect(request.headers['content-type'], startsWith('application/json'));
        expect(jsonDecode(request.body), {
          'institution_name': 'Universitas',
          'degree': '',
          'description': '',
          'started_at': '2024-08-01',
          'ended_at': '2026-06-01',
        });
        return http.Response(jsonEncode(_educationJson), 201);
      }),
    );

    final saved = await api.createEducation(
      Education.fromJson(_educationJson),
      token: 'education-token',
    );
    expect(saved.id, _educationJson['id']);
  });

  test(
    'education POST preserves the HTTP status when permission is denied',
    () async {
      final api = ApiClient(
        client: MockClient(
          (_) async => http.Response('{"detail":"Permission denied."}', 403),
        ),
      );
      await expectLater(
        api.createEducation(
          Education.fromJson(_educationJson),
          token: 'visitor-token',
        ),
        throwsA(
          isA<ApiException>().having((e) => e.statusCode, 'statusCode', 403),
        ),
      );
    },
  );
}
