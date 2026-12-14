enum RecipeCategory {
  breakfast('Breakfast'),
  lunch('Lunch'),
  dinner('Dinner'),
  dessert('Dessert');

  const RecipeCategory(this.label);

  final String label;
}

class Ingredient {
  const Ingredient({
    required this.amount,
    required this.unit,
    required this.name,
  });

  final double amount;
  final String unit;
  final String name;

  Ingredient scaled(double factor) => Ingredient(
        amount: amount * factor,
        unit: unit,
        name: name,
      );
}

class Recipe {
  const Recipe({
    required this.id,
    required this.title,
    required this.description,
    required this.emoji,
    required this.category,
    required this.minutes,
    required this.baseServings,
    required this.difficulty,
    required this.tags,
    required this.ingredients,
    required this.steps,
  });

  final String id;
  final String title;
  final String description;
  final String emoji;
  final RecipeCategory category;
  final int minutes;
  final int baseServings;
  final String difficulty;
  final List<String> tags;
  final List<Ingredient> ingredients;
  final List<String> steps;
}
