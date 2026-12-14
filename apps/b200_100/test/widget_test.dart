import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_100/main.dart';

void main() {
  testWidgets('renders the workout log and logs an exercise', (tester) async {
    await tester.pumpWidget(const BoundApp());

    expect(find.text('Workout Log'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
    expect(find.text('No exercises yet'), findsOneWidget);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField), 'Bench press');
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    expect(find.text('Bench press'), findsOneWidget);
    expect(find.text('No sets yet'), findsOneWidget);
  });
}
