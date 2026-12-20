import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_32_0/main.dart';

void main() {
  testWidgets('shows the daily checklist and checks off a habit',
      (WidgetTester tester) async {
    await tester.pumpWidget(const LoadApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Drink 8 glasses of water'), findsOneWidget);
    expect(find.text('0 of 3 done'), findsOneWidget);

    await tester.tap(find.text('Drink 8 glasses of water'));
    await tester.pumpAndSettle();

    expect(find.text('1 of 3 done'), findsOneWidget);
    expect(find.text('Nice start'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.checklist_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Your habits'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.insights_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Last 7 days'), findsOneWidget);
  });

  testWidgets('creates a new habit from the Habits tab',
      (WidgetTester tester) async {
    await tester.pumpWidget(const LoadApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.checklist_outlined));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey<String>('new-habit-button')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey<String>('editor-name-field')),
      'Stretch for 5 minutes',
    );
    final submit = find.byKey(const ValueKey<String>('editor-submit'));
    await tester.ensureVisible(submit);
    await tester.pumpAndSettle();
    await tester.tap(submit);
    await tester.pumpAndSettle();

    expect(find.text('Stretch for 5 minutes'), findsOneWidget);
    expect(find.text('4 habits'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.today_outlined));
    await tester.pumpAndSettle();
    expect(find.text('0 of 4 done'), findsOneWidget);

    await tester.drag(find.text('Daily checklist'), const Offset(0, -320));
    await tester.pumpAndSettle();
    expect(find.text('Stretch for 5 minutes'), findsOneWidget);
  });

  testWidgets('lays out every tab on a phone at 135% text scale',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(const LoadApp());
    await tester.pumpAndSettle();
    expect(find.text('Daily checklist'), findsOneWidget);

    await tester.tap(find.text('Drink 8 glasses of water'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.checklist_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Your habits'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.insights_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Last 7 days'), findsOneWidget);
  });
}
