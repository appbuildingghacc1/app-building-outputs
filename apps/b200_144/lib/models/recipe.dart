class Recipe {
  const Recipe({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.emoji,
    required this.minutes,
    required this.servings,
    required this.ingredients,
    required this.steps,
    this.isFavorite = false,
  });

  final String id;
  final String title;
  final String description;
  final String category;
  final String emoji;
  final int minutes;
  final int servings;
  final List<String> ingredients;
  final List<String> steps;
  final bool isFavorite;

  Recipe copyWith({bool? isFavorite}) {
    return Recipe(
      id: id,
      title: title,
      description: description,
      category: category,
      emoji: emoji,
      minutes: minutes,
      servings: servings,
      ingredients: ingredients,
      steps: steps,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}
