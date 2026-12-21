import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stress_46/main.dart';

void main() {
  testWidgets('shows the daily checklist on launch',
      (WidgetTester tester) async {
    await tester.pumpWidget(const Stress46App());
    await tester.pumpAndSettle();

    expect(find.text('Today'), findsWidgets);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(Checkbox), findsWidgets);
  });
}
