import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_175/main.dart';

void main() {
  testWidgets('workout log renders seeded workouts', (tester) async {
    await tester.pumpWidget(const BoundApp());
    await tester.pumpAndSettle();

    expect(find.text('Lift Log'), findsOneWidget);
    expect(find.text('Push Day'), findsOneWidget);
    expect(find.text('Leg Day'), findsOneWidget);
  });
}
