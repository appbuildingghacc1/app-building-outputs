import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_161/main.dart';

void main() {
  testWidgets('shows the empty notes screen with an add button',
      (WidgetTester tester) async {
    await tester.pumpWidget(const NotesApp());

    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('No notes yet'), findsOneWidget);
    expect(find.widgetWithText(FloatingActionButton, 'Add note'), findsOneWidget);
  });
}
