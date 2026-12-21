import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stress_94/main.dart';

void main() {
  testWidgets('renders the daily checklist', (WidgetTester tester) async {
    await tester.pumpWidget(const Stress94App());
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Today'), findsWidgets);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Morning stretch'), findsOneWidget);
  });
}
