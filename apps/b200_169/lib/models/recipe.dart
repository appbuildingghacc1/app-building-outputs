class Recipe {
  const Recipe({
    required this.id,
    required this.title,
    required this.emoji,
    required this.description,
    required this.minutes,
    required this.servings,
    required this.tags,
    required this.ingredients,
    required this.steps,
  });

  final String id;
  final String title;
  final String emoji;
  final String description;
  final int minutes;
  final int servings;
  final List<String> tags;
  final List<String> ingredients;
  final List<String> steps;
}
