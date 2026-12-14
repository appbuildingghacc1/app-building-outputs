class Recipe {
  const Recipe({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.minutes,
    required this.servings,
    required this.emoji,
    required this.ingredients,
    required this.steps,
    this.favorite = false,
  });

  final String id;
  final String title;
  final String description;
  final String category;
  final int minutes;
  final int servings;
  final String emoji;
  final List<String> ingredients;
  final List<String> steps;
  final bool favorite;

  Recipe copyWith({
    String? title,
    String? description,
    String? category,
    int? minutes,
    int? servings,
    String? emoji,
    List<String>? ingredients,
    List<String>? steps,
    bool? favorite,
  }) {
    return Recipe(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      minutes: minutes ?? this.minutes,
      servings: servings ?? this.servings,
      emoji: emoji ?? this.emoji,
      ingredients: ingredients ?? this.ingredients,
      steps: steps ?? this.steps,
      favorite: favorite ?? this.favorite,
    );
  }
}
