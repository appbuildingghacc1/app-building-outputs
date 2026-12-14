import 'package:bound_b200_147/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows the daily habit checklist', (WidgetTester tester) async {
    await tester.pumpWidget(const HabitTrackerApp());

    expect(find.text('Daily Habits'), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.widgetWithText(FloatingActionButton, 'New habit'), findsOneWidget);
  });
}
