import 'package:flutter/material.dart';

@immutable
class Recipe {
  const Recipe({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.minutes,
    required this.servings,
    required this.ingredients,
    required this.steps,
    required this.emoji,
    required this.accent,
  });

  final String id;
  final String title;
  final String description;
  final String category;
  final int minutes;
  final int servings;
  final List<String> ingredients;
  final List<String> steps;
  final String emoji;
  final Color accent;
}
