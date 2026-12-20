import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_40_0/main.dart';

void main() {
  testWidgets('renders the daily checklist and navigation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const Load40App());
    await tester.pumpAndSettle();

    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
