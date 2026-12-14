import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_113/main.dart';

void main() {
  testWidgets('renders the expense tracker home screen', (tester) async {
    await tester.pumpWidget(const ExpenseApp());
    await tester.pumpAndSettle();

    expect(find.text('Expenses'), findsOneWidget);
    expect(find.text('Total spent'), findsOneWidget);
    expect(find.text('Add expense'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });

  testWidgets('adds a new expense through the form', (tester) async {
    await tester.pumpWidget(const ExpenseApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add expense'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'Bus ticket');
    await tester.enterText(find.byType(TextFormField).at(1), '2.50');
    await tester.tap(find.text('Save expense'));
    await tester.pumpAndSettle();

    expect(find.text('Bus ticket'), findsOneWidget);
    expect(find.text('\$2.50'), findsWidgets);
  });
}
