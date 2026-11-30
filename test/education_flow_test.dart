import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/main.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _login(WidgetTester tester) async {
  final inputs = find.byType(TextFormField);
  await tester.enterText(inputs.first, 'owner');
  await tester.enterText(inputs.last, 'test-password');
  await _tap(tester, find.widgetWithText(ElevatedButton, 'Login'));
}

void main() {
  testWidgets(
    'public Education drawer link opens a list with retry and refresh',
    (tester) async {
      var reads = 0;
      final api = ApiClient(
        client: MockClient((request) async {
          expect(request.method, 'GET');
          expect(request.url.path, '/api/v1/educations/');
          expect(request.headers, isNot(contains('authorization')));
          return ++reads == 1
              ? http.Response('', 503)
              : http.Response('[]', 200);
        }),
      );

      await tester.pumpWidget(MyApp(apiClient: api));
      await _tap(tester, find.byTooltip('Open navigation menu'));
      await _tap(tester, find.text('Education'));
      await _tap(tester, find.text('Retry'));
      expect(find.text('No education entries found.'), findsOneWidget);
      await tester.drag(find.byType(RefreshIndicator), const Offset(0, 420));
      await tester.pumpAndSettle();
      expect(reads, 3);
    },
  );

  testWidgets(
    'education form preserves dates and input after a revoked token',
    (tester) async {
      var reads = 0;
      var writes = 0;
      var logins = 0;
      Map<String, dynamic>? stored;
      final api = ApiClient(
        client: MockClient((request) async {
          if (request.method == 'GET') {
            expect(request.url.path, '/api/v1/educations/');
            expect(request.headers, isNot(contains('authorization')));
            reads++;
            return http.Response(jsonEncode([?stored]), 200);
          }
          if (request.url.path == '/api/v1/auth/token/') {
            return http.Response(
              jsonEncode({'token': 'token-${++logins}'}),
              200,
            );
          }
          expect(request.method, 'POST');
          expect(request.url.path, '/api/v1/educations/');
          expect(request.headers['authorization'], 'Token token-${++writes}');
          final payload = jsonDecode(request.body) as Map<String, dynamic>;
          expect(payload['institution_name'], 'Universitas');
          expect(payload['degree'], 'Ilmu Komputer');
          expect(payload['description'], 'Deskripsi pendidikan');
          expect(payload['started_at'], matches(r'^\d{4}-\d{2}-\d{2}$'));
          expect(payload['ended_at'], payload['started_at']);
          if (writes == 1) {
            return http.Response('{"detail":"Invalid token."}', 401);
          }
          stored = {
            ...payload,
            'id': 'ac2be599-c76c-4833-b2b2-e2a393e510ab',
            'star_count': 2,
            'starred_by_names': 'tester, reviewer',
          };
          return http.Response(jsonEncode(stored), 201);
        }),
      );

      await tester.pumpWidget(MyApp(apiClient: api));
      await _tap(tester, find.text('Lihat Pendidikan'));
      expect(find.text('No education entries found.'), findsOneWidget);

      await _tap(tester, find.byTooltip('Open navigation menu'));
      await _tap(tester, find.text('Add Education'));
      expect(find.text('Add Education Form'), findsNothing);
      await _login(tester);
      expect(find.text('Add Education Form'), findsOneWidget);

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.first, 'Universitas');
      await tester.enterText(fields.at(1), 'Ilmu Komputer');
      await tester.enterText(fields.last, 'Deskripsi pendidikan');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      for (var i = 0; i < 2; i++) {
        await _tap(tester, find.byIcon(Icons.calendar_today_outlined).at(i));
        await _tap(tester, find.text('OK'));
      }

      await _tap(tester, find.text('Save'));
      expect(find.widgetWithText(ElevatedButton, 'Login'), findsOneWidget);
      expect(writes, 1);
      await _login(tester);
      expect(find.text('Universitas'), findsOneWidget);
      expect(writes, 1);
      await _tap(tester, find.text('Save'));
      expect(find.text('Pendidikan berhasil ditambahkan!'), findsOneWidget);
      expect(find.textContaining('Tanggal Selesai:'), findsOneWidget);
      await _tap(tester, find.text('OK'));
      expect(reads, 2);

      await _tap(tester, find.text('Universitas'));
      expect(find.text('Degree: Ilmu Komputer'), findsOneWidget);
      expect(find.text('Deskripsi pendidikan'), findsOneWidget);
      expect(find.text('Stars: 2'), findsOneWidget);
      expect(find.text('Starred by: tester, reviewer'), findsOneWidget);
    },
  );
}
