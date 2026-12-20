import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:load_12_1/main.dart';
import 'package:load_12_1/state/habit_store.dart';

void main() {
  testWidgets('shows the daily checklist and can check off a habit',
      (WidgetTester tester) async {
    final HabitStore store = HabitStore(now: () => DateTime(2026, 12, 20));

    await tester.pumpWidget(HabitTrackerApp(store: store));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);
    expect(find.text('2 of 4 done'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('habit-tile-habit-2')));
    await tester.pumpAndSettle();

    expect(store.isDoneToday('habit-2'), isTrue);
    expect(find.text('3 of 4 done'), findsOneWidget);
  });
}
