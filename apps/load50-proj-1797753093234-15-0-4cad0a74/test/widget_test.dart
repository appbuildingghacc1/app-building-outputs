import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_15_0/main.dart';

void main() {
  testWidgets('shows the daily checklist and its main action', (tester) async {
    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Today'), findsWidgets);
    expect(find.text('Daily progress'), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Add habit'), findsOneWidget);
  });
}
