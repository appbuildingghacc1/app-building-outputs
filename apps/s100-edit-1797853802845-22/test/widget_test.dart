import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stress_22/main.dart';

void main() {
  testWidgets('shows the daily checklist and navigation', (WidgetTester tester) async {
    await tester.pumpWidget(const Stress22App());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Today'), findsWidgets);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);
  });
}
