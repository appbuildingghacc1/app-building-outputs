import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_31_0/main.dart';
import 'package:load_31_0/widgets/progress_ring.dart';

void main() {
  testWidgets('shows the daily checklist and progress', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const LoadApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.byType(ProgressRing), findsOneWidget);
  });
}
