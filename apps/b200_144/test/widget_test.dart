import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_144/main.dart';

void main() {
  testWidgets('recipe box shows the recipe list', (WidgetTester tester) async {
    await tester.pumpWidget(const RecipeBoxApp());
    await tester.pumpAndSettle();

    expect(find.text('Recipe Box'), findsOneWidget);
    expect(find.text('Creamy Tomato Pasta'), findsOneWidget);
    expect(find.byIcon(Icons.favorite), findsWidgets);
  });
}
