import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stress_40/main.dart';

void main() {
  testWidgets('shows the daily checklist, toggles a habit and navigates',
      (tester) async {
    await tester.pumpWidget(const Stress40App());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);
    expect(find.byType(Checkbox), findsWidgets);

    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();

    expect(find.text('Last 7 days'), findsOneWidget);
  });
}
