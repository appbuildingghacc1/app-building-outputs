import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_079/data/recipe_store.dart';
import 'package:bound_b200_079/main.dart';

void main() {
  testWidgets('recipe box shows the list screen', (WidgetTester tester) async {
    await tester.pumpWidget(RecipeBoxApp(store: RecipeStore()));
    await tester.pumpAndSettle();

    expect(find.text('Recipe Box'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('New recipe'), findsOneWidget);
    expect(find.text('Avocado Toast'), findsOneWidget);
  });
}
