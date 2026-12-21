import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stress_25/main.dart';

void main() {
  testWidgets('shows the daily checklist and tracks a habit', (WidgetTester tester) async {
    await tester.pumpWidget(const HabitApp());
    await tester.pumpAndSettle();

    expect(find.text('Your daily checklist'), findsOneWidget);
    expect(find.text("Today's habits"), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);

    await tester.tap(find.text('Drink water'));
    await tester.pumpAndSettle();
    expect(find.text('2 of 4 complete'), findsOneWidget);
  });
}
