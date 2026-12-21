import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_48/main.dart';

void main() {
  testWidgets('shows the daily checklist on launch', (WidgetTester tester) async {
    await tester.pumpWidget(const Stress48App());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Drink a glass of water'), findsOneWidget);
  });
}
