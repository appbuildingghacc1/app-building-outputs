import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_112/main.dart';

void main() {
  testWidgets('renders the tracker and checks off the first habit',
      (WidgetTester tester) async {
    await tester.pumpWidget(const HabitApp());

    expect(find.text('Habit Tracker'), findsOneWidget);
    expect(find.text('Drink 8 glasses of water'), findsOneWidget);
    expect(find.byType(Checkbox), findsNWidgets(4));

    final Finder firstCheckbox = find.byType(Checkbox).first;
    expect(tester.widget<Checkbox>(firstCheckbox).value, isFalse);

    await tester.tap(firstCheckbox);
    await tester.pumpAndSettle();

    expect(tester.widget<Checkbox>(firstCheckbox).value, isTrue);
    expect(find.text('1/4'), findsOneWidget);
  });
}
