import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stress_83/main.dart';

void main() {
  testWidgets('today screen shows the daily checklist', (tester) async {
    await tester.pumpWidget(const StressApp());
    await tester.pumpAndSettle();

    expect(find.text('Today'), findsWidgets);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
