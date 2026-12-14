import 'package:bound_b200_162/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders the daily habit checklist', (tester) async {
    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pumpAndSettle();

    expect(find.text('Bound b200_162'), findsOneWidget);
    expect(find.byKey(const Key('habit-list')), findsOneWidget);
    expect(find.text("Today's checklist"), findsOneWidget);
  });
}
