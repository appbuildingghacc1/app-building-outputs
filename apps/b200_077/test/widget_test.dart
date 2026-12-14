import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_077/main.dart';

void main() {
  testWidgets('renders the daily checklist and add-habit action', (
    tester,
  ) async {
    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pumpAndSettle();

    expect(find.text('Bound b200_077'), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);
    expect(find.text('New habit'), findsOneWidget);
  });
}
