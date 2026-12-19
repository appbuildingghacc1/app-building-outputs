import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:load_test_2/main.dart';
import 'package:load_test_2/screens/today_screen.dart';
import 'package:load_test_2/widgets/habit_check_tile.dart';

void main() {
  testWidgets('daily checklist shows seeded habits and toggles a check-in', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);
    expect(find.text('3 of 5 complete'), findsOneWidget);

    final Finder todayScroll = find.descendant(
      of: find.byType(TodayScreen),
      matching: find.byType(Scrollable),
    );
    final Finder runTile = find.widgetWithText(HabitCheckTile, 'Morning run');
    await tester.scrollUntilVisible(
      runTile,
      120,
      scrollable: todayScroll.first,
    );
    await tester.drag(todayScroll.first, const Offset(0, -220));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: runTile, matching: find.text('Done today')),
      findsNothing,
    );

    await tester.tap(runTile);
    await tester.pumpAndSettle();

    expect(
      find.descendant(of: runTile, matching: find.text('Done today')),
      findsOneWidget,
    );
  });
}
