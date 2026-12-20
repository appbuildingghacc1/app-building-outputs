import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_47_0/main.dart';
import 'package:load_47_0/state/habit_store.dart';

void main() {
  testWidgets('shows the daily checklist', (tester) async {
    final store = HabitStore.seeded();
    await tester.pumpWidget(HabitTrackerApp(store: store));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Today'), findsWidgets);
    expect(find.text("Today's progress"), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);
  });
}
