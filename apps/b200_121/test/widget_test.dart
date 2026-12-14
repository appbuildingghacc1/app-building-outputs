import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_121/main.dart';
import 'package:bound_b200_121/state/notes_store.dart';

void main() {
  testWidgets('notes list renders and a note can be added', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(NotesApp(store: NotesStore()));

    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('No notes yet'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(find.text('New note'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'Groceries');
    await tester.enterText(find.byType(TextField).last, 'Milk and eggs');
    await tester.tap(find.text('Add note'));
    await tester.pumpAndSettle();

    expect(find.text('Groceries'), findsOneWidget);
    expect(find.text('1 note'), findsOneWidget);
  });
}
