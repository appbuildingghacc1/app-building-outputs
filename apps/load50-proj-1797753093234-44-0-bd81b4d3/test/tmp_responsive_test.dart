import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_44_0/main.dart';
import 'package:load_44_0/screens/habits_screen.dart';
import 'package:load_44_0/screens/progress_screen.dart';
import 'package:load_44_0/screens/today_screen.dart';

Finder _scrollableIn(Type screen) =>
    find.descendant(of: find.byType(screen), matching: find.byType(Scrollable)).first;

Finder _nav(String label) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

Future<void> _reveal(WidgetTester tester, Finder target, Finder scrollable) async {
  await tester.scrollUntilVisible(target, 120, scrollable: scrollable);
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
}

Future<void> _pumpApp(
  WidgetTester tester, {
  Size size = const Size(320, 640),
  double textScale = 1.35,
  Brightness brightness = Brightness.light,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  tester.platformDispatcher.platformBrightnessTestValue = brightness;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
  await tester.pumpWidget(const HabitTrackerApp());
  await tester.pumpAndSettle();
}

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('small phone 135% ${brightness.name}', (tester) async {
      await _pumpApp(tester, brightness: brightness);
      expect(tester.takeException(), isNull);
      expect(find.text('Daily checklist'), findsOneWidget);

      // Uncheck and re-check the first habit.
      final first = find.text('Drink a glass of water');
      await _reveal(tester, first, _scrollableIn(TodayScreen));
      expect(tester.takeException(), isNull);
      await tester.tap(first);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(first);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Complete everything and trigger the completion snack bar.
      for (final name in <String>[
        'Read ten pages',
        'Walk for twenty minutes',
        "Plan tomorrow's top three",
      ]) {
        final item = find.text(name);
        await _reveal(tester, item, _scrollableIn(TodayScreen));
        expect(tester.takeException(), isNull);
        await tester.tap(item);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
      expect(find.text('All done for today. Lovely work.'), findsOneWidget);

      // Habits tab.
      await tester.tap(_nav('Habits'));
      await tester.pumpAndSettle();
      expect(find.text('A routine that fits your day'), findsOneWidget);
      expect(tester.takeException(), isNull);

      final habitsScrollable = find.descendant(
        of: find.byType(HabitsScreen),
        matching: find.byType(Scrollable),
      );
      await _reveal(tester, find.text('Anytime'), habitsScrollable.at(1));
      expect(tester.takeException(), isNull);

      // Filter chip for the evening and open the overflow menu.
      await tester.drag(habitsScrollable.at(1), const Offset(-300, 0));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Evening'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final menu = find.byIcon(Icons.more_vert_rounded).first;
      await _reveal(tester, menu, habitsScrollable.first);
      await tester.tap(menu);
      await tester.pumpAndSettle();
      expect(find.text('Delete habit'), findsOneWidget);
      final menuError = tester.takeException();
      if (menuError is FlutterError) debugPrint(menuError.toStringDeep());
      expect(menuError, isNull);

      // Delete and undo.
      await tester.tap(find.text('Delete habit'));
      await tester.pumpAndSettle();
      expect(find.text('Delete habit?'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.textContaining('deleted'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Progress tab.
      await tester.tap(_nav('Progress'));
      await tester.pumpAndSettle();
      expect(find.text('Weekly completion'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.drag(_scrollableIn(ProgressScreen), const Offset(0, -400));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // New habit sheet from Today.
      await tester.tap(_nav('Today'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('today-new-habit-button')));
      await tester.pumpAndSettle();
      expect(find.text('New habit'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Validation.
      await tester.tap(find.byKey(const ValueKey('save-habit-button')));
      await tester.pumpAndSettle();
      expect(find.text('Give your habit a short name.'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Save.
      await tester.enterText(
        find.byKey(const ValueKey('habit-name-field')),
        'Journal for five minutes',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('save-habit-button')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Journal for five minutes'), findsWidgets);
      await _reveal(
        tester,
        find.text('Journal for five minutes').first,
        _scrollableIn(TodayScreen),
      );
      expect(tester.takeException(), isNull);
    });
  }
}
