import 'package:bound_b200_134/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows the recipe box and opens a recipe', (tester) async {
    await tester.pumpWidget(const RecipeBoxApp());
    await tester.pumpAndSettle();

    expect(find.text('My Recipe Box'), findsOneWidget);
    expect(find.text('Lemon Blueberry Pancakes'), findsOneWidget);

    await tester.tap(find.text('Lemon Blueberry Pancakes'));
    await tester.pumpAndSettle();

    expect(find.text('Ingredients'), findsWidgets);
    expect(find.text('Method'), findsOneWidget);
  });
}
