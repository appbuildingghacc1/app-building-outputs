import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simple_notes/src/app.dart';

void main() {
  testWidgets('home screen shows the notes title and new note action',
      (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});

    await tester.pumpWidget(const SimpleNotesApp());
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('home_title')), findsOneWidget);
    expect(find.byKey(const Key('new_note_button')), findsOneWidget);
    expect(find.text('ملاحظاتي'), findsOneWidget);
    expect(find.text('ملاحظة جديدة'), findsOneWidget);
  });
}
