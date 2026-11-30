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
  testWidgets('public list supports retry, empty state and drawer navigation', (
    tester,
  ) async {
    var reads = 0;
    final api = ApiClient(
      client: MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.headers, isNot(contains('authorization')));
        reads++;
        return reads == 1 ? http.Response('', 503) : http.Response('[]', 200);
      }),
    );

    await tester.pumpWidget(MyApp(apiClient: api));
    await _tap(tester, find.byTooltip('Open navigation menu'));
    await _tap(tester, find.text('Experiences'));
    expect(find.text('Retry'), findsOneWidget);
    await _tap(tester, find.text('Retry'));
    expect(find.text('No experiences found.'), findsOneWidget);
    expect(reads, 2);
  });

  testWidgets(
    'expired token prompts login and a successful save reloads the list',
    (tester) async {
      var logins = 0;
      var writes = 0;
      var reads = 0;
      Map<String, dynamic>? stored;
      final api = ApiClient(
        client: MockClient((request) async {
          if (request.method == 'GET') {
            expect(request.url.path, '/api/v1/experiences/');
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
          if (request.url.path == '/api/v1/auth/logout/') {
            expect(request.headers['authorization'], 'Token token-2');
            return http.Response('', 204);
          }
          expect(request.method, 'POST');
          expect(request.url.path, '/api/v1/experiences/');
          expect(request.headers['authorization'], 'Token token-${++writes}');
          if (writes == 1) {
            return http.Response('{"detail":"Invalid token."}', 401);
          }
          stored = jsonDecode(request.body) as Map<String, dynamic>;
          stored!.addAll({
            'id': 'ac2be599-c76c-4833-b2b2-e2a393e510ab',
            'star_count': 2,
            'starred_by_names': 'tester, reviewer',
          });
          return http.Response(jsonEncode(stored), 201);
        }),
      );

      await tester.pumpWidget(MyApp(apiClient: api));
      await _tap(tester, find.text('Lihat Pengalaman'));
      expect(find.text('No experiences found.'), findsOneWidget);

      await _tap(tester, find.byTooltip('Open navigation menu'));
      await _tap(tester, find.text('Add Experiences'));
      expect(find.text('Add Experience Form'), findsNothing);
      await _login(tester);
      expect(find.text('Add Experience Form'), findsOneWidget);

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.first, 'Pengalaman dari Flutter');
      await tester.enterText(fields.at(1), 'Isi deskripsi pengalaman');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await _tap(tester, find.byIcon(Icons.calendar_today_outlined).first);
      await _tap(tester, find.text('OK'));

      await _tap(tester, find.text('Save'));
      expect(find.widgetWithText(ElevatedButton, 'Login'), findsOneWidget);
      expect(writes, 1);
      await _login(tester);
      expect(find.text('Pengalaman dari Flutter'), findsOneWidget);
      expect(writes, 1);
      await _tap(tester, find.text('Save'));
      expect(find.text('Pengalaman berhasil ditambahkan!'), findsOneWidget);
      await _tap(tester, find.text('OK'));
      expect(reads, 2);

      await _tap(tester, find.text('Pengalaman dari Flutter'));
      expect(find.text('Isi deskripsi pengalaman'), findsOneWidget);
      expect(find.text('Stars: 2'), findsOneWidget);
      expect(find.text('Starred by: tester, reviewer'), findsOneWidget);

      await _tap(tester, find.byTooltip('Back'));
      await _tap(tester, find.byTooltip('Open navigation menu'));
      await _tap(tester, find.text('Logout'));
      expect(find.text('Berhasil logout!'), findsOneWidget);
      await _tap(tester, find.byTooltip('Add Experience'));
      expect(find.widgetWithText(ElevatedButton, 'Login'), findsOneWidget);
    },
  );
}
