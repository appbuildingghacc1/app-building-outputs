import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stress_70/app.dart';
import 'package:stress_70/state/habit_store.dart';

void main() {
  testWidgets('shows the daily checklist', (tester) async {
    final store = HabitStore(now: DateTime(2026, 1, 15));
    addTearDown(store.dispose);

    await tester.pumpWidget(Stress70App(store: store));
    await tester.pumpAndSettle();

    expect(find.text('Stress 70'), findsWidgets);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
