import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_049/data/recipe_store.dart';
import 'package:bound_b200_049/main.dart';

void main() {
  testWidgets('recipe list renders and opens a detail screen',
      (WidgetTester tester) async {
    await tester.pumpWidget(RecipeBoxApp(store: RecipeStore()));

    expect(find.text('Recipe Box'), findsOneWidget);
    expect(find.text('Avocado Toast'), findsOneWidget);

    await tester.tap(find.text('Avocado Toast'));
    await tester.pumpAndSettle();

    expect(find.text('Ingredients'), findsOneWidget);
  });
}
