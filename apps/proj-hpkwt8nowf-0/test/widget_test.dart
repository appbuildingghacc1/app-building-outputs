import 'package:appbuilder/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('AppBuilder smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const AppBuilderApp());
    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.text('AppBuilder'), findsOneWidget);
  });
}
