import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_090/main.dart';
import 'package:bound_b200_090/workout_log.dart';

void main() {
  testWidgets('workout log renders summary and seeded exercise', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(WorkoutLogApp(log: WorkoutLog.seeded()));

    expect(find.text('Workout Log'), findsOneWidget);
    expect(find.text('Bench Press'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
