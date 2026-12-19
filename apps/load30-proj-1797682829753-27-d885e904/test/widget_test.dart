import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_test_27/app.dart';

void main() {
  testWidgets('shows the daily checklist and navigation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Your week'), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);
  });
}
