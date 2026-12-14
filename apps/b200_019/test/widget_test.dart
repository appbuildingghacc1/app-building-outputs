import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_019/main.dart';

void main() {
  testWidgets('shows the recipe list and opens a recipe', (tester) async {
    await tester.pumpWidget(const RecipeBoxApp());

    expect(find.text('Recipe Box'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Sunrise Berry Oat Bowl'), findsOneWidget);

    await tester.tap(find.text('Sunrise Berry Oat Bowl'));
    await tester.pumpAndSettle();

    expect(find.text('Ingredients'), findsOneWidget);
    expect(find.text('1 cup rolled oats'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Method'), 200);
    expect(find.text('Method'), findsOneWidget);
  });
}
