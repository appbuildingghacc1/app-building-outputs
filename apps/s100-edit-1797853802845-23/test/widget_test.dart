import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stress_23/app.dart';
import 'package:stress_23/widgets/habit_tile.dart';

void main() {
  testWidgets('shows today checklist and switches tabs', (WidgetTester tester) async {
    await tester.pumpWidget(const StressApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Today'), findsWidgets);
    expect(find.text("Today's checklist"), findsOneWidget);
    expect(find.text('Drink 8 glasses of water'), findsOneWidget);
    expect(find.byType(HabitTile), findsWidgets);

    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
    expect(find.text('Last 7 days'), findsOneWidget);
    expect(find.text('Habits this week'), findsOneWidget);

    await tester.tap(find.text('Habits'));
    await tester.pumpAndSettle();
    expect(find.text('4 habits in your routine'), findsOneWidget);
  });

  testWidgets('adds a new habit from the bottom sheet', (WidgetTester tester) async {
    await tester.pumpWidget(const StressApp());
    await tester.pumpAndSettle();

    await tester.drag(
      find.byType(CustomScrollView).first,
      const Offset(0, -500),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Add habit'));
    await tester.pumpAndSettle();

    expect(find.text('New habit'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Stretch');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Add habit').last);
    await tester.pumpAndSettle();

    expect(find.text('New habit'), findsNothing);
    expect(find.text('Stretch'), findsOneWidget);
  });

  testWidgets('stays readable on a narrow phone with large text', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(const StressApp());
    await tester.pumpAndSettle();
    expect(find.text("Today's checklist"), findsOneWidget);

    await tester.tap(find.text('Habits'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
    expect(find.text('Last 7 days'), findsOneWidget);
  });
}
