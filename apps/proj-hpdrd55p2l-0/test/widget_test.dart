import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_app/main.dart';

void main() {
  testWidgets('smoke: today, toggle habit, habits and stats tabs render', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });

    await tester.pumpWidget(const HabitApp());
    await tester.pumpAndSettle();

    expect(find.text('عاداتي'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.tap(find.text('شرب 8 أكواب ماء'));
    await tester.pumpAndSettle();
    expect(find.textContaining('أنجزت 1 من 3'), findsOneWidget);

    await tester.tap(find.text('الإحصائيات'));
    await tester.pumpAndSettle();
    expect(find.text('نشاط آخر 7 أيام'), findsOneWidget);

    await tester.tap(find.text('العادات'));
    await tester.pumpAndSettle();
    expect(find.text('كل العادات'), findsOneWidget);

    await tester.tap(find.text('اليوم'));
    await tester.pumpAndSettle();
    expect(find.text('عادات اليوم'), findsWidgets);
  });
}
