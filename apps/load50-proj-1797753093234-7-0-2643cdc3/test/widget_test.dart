import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_7_0/main.dart';

void main() {
  testWidgets('renders the daily habit checklist', (WidgetTester tester) async {
    await tester.pumpWidget(const Load70App());
    await tester.pumpAndSettle();

    expect(find.text('Load 7-0'), findsOneWidget);
    expect(find.text('Make today count.'), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
