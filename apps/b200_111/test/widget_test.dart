import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_111/app.dart';

void main() {
  testWidgets('creating a note shows it in the list', (tester) async {
    await tester.pumpWidget(const NotesApp());

    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('No notes yet'), findsOneWidget);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(find.text('New note'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'Groceries');
    await tester.enterText(
      find.byType(TextField).last,
      'Milk, eggs, bread',
    );
    await tester.pump();

    await tester.tap(find.widgetWithText(FilledButton, 'Save note'));
    await tester.pumpAndSettle();

    expect(find.text('No notes yet'), findsNothing);
    expect(find.text('Groceries'), findsOneWidget);
    expect(find.text('Milk, eggs, bread'), findsOneWidget);
  });
}
