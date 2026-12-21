import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_66/app.dart';
import 'package:stress_66/state/habit_store.dart';

void main() {
  testWidgets('shows the daily checklist and navigation', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(
      Stress66App(store: HabitStore(now: DateTime(2026, 12, 21))),
    );
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Today'), findsWidgets);
    expect(find.text('Daily checklist'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Morning walk'), 200);
    await tester.pumpAndSettle();

    expect(find.text('Morning walk'), findsOneWidget);
  });
}
