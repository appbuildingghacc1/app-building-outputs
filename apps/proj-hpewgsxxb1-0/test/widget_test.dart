import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_app/main.dart';

void main() {
  testWidgets('shows the library and reads an extracted demo page', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;

    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });

    await tester.pumpWidget(const ReaderApp());
    expect(find.text('مكتبتي'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.pumpAndSettle();

    expect(find.text('أضف ملف PDF'), findsOneWidget);
    expect(find.text('ماذا تقرأ اليوم؟'), findsOneWidget);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -420));
    await tester.pumpAndSettle();

    expect(find.text('رسالة في القراءة الهادئة'), findsOneWidget);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -320));
    await tester.pumpAndSettle();

    expect(find.text('عادات صغيرة تصنع قراءة كبيرة'), findsOneWidget);

    await tester.tap(find.text('القراءة'));
    await tester.pumpAndSettle();

    final pages = tester.widgetList<SelectableText>(
      find.byType(SelectableText),
    );
    expect(
      pages.any((page) => (page.data ?? '').contains('ابدأ بمكان هادئ')),
      isTrue,
    );
    expect(find.text('التالي'), findsOneWidget);

    await tester.tap(find.text('الذوق'));
    await tester.pumpAndSettle();
    expect(find.text('اجعل القراءة على مزاجك'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('معاينة مباشرة'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('معاينة مباشرة'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('لنبدأ القراءة'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('لنبدأ القراءة'), findsOneWidget);
  });
}
