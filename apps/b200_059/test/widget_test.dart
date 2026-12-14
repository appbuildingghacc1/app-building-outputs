import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_059/main.dart';

void main() {
  testWidgets('shows the recipe box list and opens a recipe', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const RecipeBoxApp());
    await tester.pumpAndSettle();

    expect(find.text('Recipe Box'), findsOneWidget);
    expect(find.text('Sunny Lemon Pasta'), findsOneWidget);

    await tester.tap(find.text('Sunny Lemon Pasta'));
    await tester.pumpAndSettle();

    expect(find.text('Ingredients'), findsOneWidget);
    expect(find.byType(CheckboxListTile), findsWidgets);
  });
}
