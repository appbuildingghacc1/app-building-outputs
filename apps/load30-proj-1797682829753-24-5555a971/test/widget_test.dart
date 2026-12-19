import 'package:flutter_test/flutter_test.dart';

import 'package:load_test_24/main.dart';

void main() {
  testWidgets('shows the daily checklist and checks a habit off', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const HabitApp());
    await tester.pumpAndSettle();

    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Morning walk'), findsOneWidget);
    expect(find.text('1 of 4 done'), findsOneWidget);

    await tester.tap(find.text('Morning walk'));
    await tester.pumpAndSettle();

    expect(find.text('2 of 4 done'), findsOneWidget);
  });
}
