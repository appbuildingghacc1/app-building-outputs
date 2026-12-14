import 'package:bound_b200_171/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('notes list renders with an add note action', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const NotesApp());
    await tester.pumpAndSettle();

    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('Add note'), findsOneWidget);
    expect(find.byIcon(Icons.add), findsOneWidget);
  });
}
