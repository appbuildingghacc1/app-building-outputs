import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_44_0/main.dart';

void main() {
  testWidgets('shows the daily checklist and navigation', (tester) async {
    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pumpAndSettle();

    expect(find.text('Load 44-0'), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Drink a glass of water'), findsOneWidget);
  });
}
