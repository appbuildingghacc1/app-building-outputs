import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:load_25_1/main.dart';

void main() {
  testWidgets('shows the daily checklist and navigation', (tester) async {
    await tester.pumpWidget(const HabitApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Morning walk'), findsOneWidget);
    expect(find.byType(Checkbox), findsWidgets);
  });
}
