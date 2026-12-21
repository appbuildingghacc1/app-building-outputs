import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stress_90/main.dart';

void main() {
  testWidgets(
    'Stress 90 shows the daily checklist and navigates between sections',
    (tester) async {
      tester.view.physicalSize = const Size(390 * 3, 844 * 3);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.platformDispatcher.textScaleFactorTestValue = 1.35;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await tester.pumpWidget(const Stress90App());
      await tester.pumpAndSettle();

      expect(find.text('Stress 90'), findsWidgets);
      expect(find.text("Today's checklist"), findsOneWidget);
      expect(find.text('Finish check-in'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Box breathing'),
        180,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Box breathing'), findsOneWidget);

      await tester.tap(find.text('Journey'));
      await tester.pumpAndSettle();
      expect(find.text('Current streak'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('The 90-day map'),
        220,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('The 90-day map'), findsOneWidget);

      await tester.tap(find.text('Habits'));
      await tester.pumpAndSettle();
      expect(find.text('Daily reset'), findsOneWidget);
      expect(find.text('Add habit'), findsOneWidget);
    },
  );
}
