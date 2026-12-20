import 'package:flutter_test/flutter_test.dart';
import 'package:load_15_1/main.dart';
import 'package:load_15_1/state/habit_store.dart';

void main() {
  testWidgets('daily checklist loads and completes all habits', (
    tester,
  ) async {
    final store = HabitStore(today: DateTime(2026, 12, 20));
    await tester.pumpWidget(HabitTrackerApp(store: store));
    await tester.pumpAndSettle();

    expect(find.text('Today'), findsWidgets);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Complete all'), 200);
    await tester.tap(find.text('Complete all'));
    await tester.pumpAndSettle();

    expect(find.text('Reset today'), findsOneWidget);
    expect(store.doneCount(DateTime(2026, 12, 20)), 5);
  });
}
