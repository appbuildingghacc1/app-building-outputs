import 'package:flutter_test/flutter_test.dart';
import 'package:load_12_0/main.dart';
import 'package:load_12_0/state/habit_store.dart';

void main() {
  testWidgets('shows the daily checklist and checks off a habit',
      (tester) async {
    final store = HabitStore(clock: () => DateTime(2026, 12, 20, 10));
    await tester.pumpWidget(Load120App(store: store));
    await tester.pumpAndSettle();

    expect(find.text('Daily load'), findsOneWidget);
    expect(find.text('Drink 2L of water'), findsOneWidget);

    await tester.tap(find.text('Drink 2L of water'));
    await tester.pumpAndSettle();

    expect(store.isDone('habit_1'), isTrue);
    expect(find.text('1 of 6'), findsOneWidget);
  });
}
