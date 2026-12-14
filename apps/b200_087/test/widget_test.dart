import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_087/main.dart';

void main() {
  testWidgets('renders the daily checklist with seeded habits', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pumpAndSettle();

    expect(find.text('Daily Habits'), findsOneWidget);
    expect(find.text("Today's checklist"), findsOneWidget);
    expect(find.text('Drink 8 glasses of water'), findsOneWidget);
    expect(find.byType(Checkbox), findsWidgets);
    expect(find.text('2 of 4 habits done'), findsOneWidget);

    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();

    expect(find.text('1 of 4 habits done'), findsOneWidget);
  });
}
