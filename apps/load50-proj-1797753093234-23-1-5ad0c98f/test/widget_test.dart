import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_23_1/main.dart';

void main() {
  testWidgets('daily checklist renders and can be checked off', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const HabitApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Today'), findsWidgets);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);

    await tester.tap(find.text('Drink water'));
    await tester.pumpAndSettle();

    expect(find.text('1 of 5'), findsOneWidget);
  });
}
