import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myportofolio_mobile/screens/education_form.dart';

void main() {
  testWidgets('Education requires an end date before submitting', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: EducationFormPage()));
    await tester.enterText(find.byType(TextFormField).first, 'Universitas');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    final startCalendar = find.byIcon(Icons.calendar_today_outlined).first;
    await tester.ensureVisible(startCalendar);
    await tester.tap(startCalendar);
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    final save = find.text('Save');
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Tanggal selesai wajib diisi'), findsOneWidget);
  });
}
