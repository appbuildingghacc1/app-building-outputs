import 'package:bound_b200_154/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('recipe list opens a recipe detail screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const RecipeBoxApp());
    await tester.pumpAndSettle();

    expect(find.text('Recipe Box'), findsOneWidget);
    expect(find.text('Lemon Herb Pasta'), findsOneWidget);

    await tester.tap(find.text('Lemon Herb Pasta'));
    await tester.pumpAndSettle();

    expect(find.text('Lemon Herb Pasta'), findsOneWidget);
    expect(find.text('Dinner'), findsWidgets);
    expect(find.byIcon(Icons.favorite_border), findsWidgets);
  });
}
