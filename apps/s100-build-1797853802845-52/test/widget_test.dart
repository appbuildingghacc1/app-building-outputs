import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stress_52/main.dart';

void main() {
  testWidgets('shows the daily checklist on launch',
      (WidgetTester tester) async {
    await tester.pumpWidget(const Stress52App());
    await tester.pumpAndSettle();

    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Two-minute breathing'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
