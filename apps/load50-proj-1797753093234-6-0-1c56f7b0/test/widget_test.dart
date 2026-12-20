import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_6_0/main.dart';

void main() {
  testWidgets('Load 6-0 opens on the daily checklist', (tester) async {
    await tester.pumpWidget(const Load60App());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Today'), findsWidgets);
    expect(find.text('Progress'), findsWidgets);
    expect(find.text('Habits'), findsWidgets);

    await tester.scrollUntilVisible(
      find.text('Daily checklist'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Daily checklist'), findsOneWidget);
  });
}
