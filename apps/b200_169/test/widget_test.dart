import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_169/main.dart';

void main() {
  testWidgets('recipe box shows the seeded recipe list', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const RecipeBoxApp());

    expect(find.text('Recipe Box'), findsOneWidget);
    expect(find.text('Fluffy Pancakes'), findsOneWidget);
    expect(find.byType(ListView), findsOneWidget);
  });
}
