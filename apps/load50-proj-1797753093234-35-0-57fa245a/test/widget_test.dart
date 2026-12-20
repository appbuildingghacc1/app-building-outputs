import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:load_35_0/main.dart';

void main() {
  testWidgets('shows the daily checklist and navigation', (tester) async {
    await tester.pumpWidget(const HabitApp());
    await tester.pump(const Duration(milliseconds: 800));

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Today'), findsWidgets);
    expect(find.text('Your checklist'), findsOneWidget);
    expect(find.text('Drink 8 glasses of water'), findsOneWidget);
  });
}
