class Recipe {
  const Recipe({
    required this.id,
    required this.title,
    required this.description,
    required this.emoji,
    required this.category,
    required this.minutes,
    required this.servings,
    required this.ingredients,
    required this.steps,
  });

  final String id;
  final String title;
  final String description;
  final String emoji;
  final String category;
  final int minutes;
  final int servings;
  final List<String> ingredients;
  final List<String> steps;
}
