import 'package:flutter/foundation.dart';

@immutable
class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.colorValue,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String emoji;
  final int colorValue;
  final DateTime createdAt;

  Habit copyWith({
    String? name,
    String? emoji,
    int? colorValue,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      emoji: emoji ?? this.emoji,
      colorValue: colorValue ?? this.colorValue,
      createdAt: createdAt,
    );
  }
}

class HabitAccent {
  const HabitAccent(this.label, this.color);

  final String label;
  final int color;
}

const List<HabitAccent> habitAccents = [
  HabitAccent('Indigo', 0xFF4F46E5),
  HabitAccent('Teal', 0xFF0D9488),
  HabitAccent('Rose', 0xFFE11D48),
  HabitAccent('Amber', 0xFFD97706),
  HabitAccent('Violet', 0xFF7C3AED),
  HabitAccent('Forest', 0xFF16A34A),
];

class HabitEmoji {
  const HabitEmoji(this.emoji, this.label);

  final String emoji;
  final String label;
}

const List<HabitEmoji> habitEmojis = [
  HabitEmoji('💧', 'Water'),
  HabitEmoji('🏃', 'Move'),
  HabitEmoji('📖', 'Read'),
  HabitEmoji('🧘', 'Meditate'),
  HabitEmoji('🥗', 'Eat well'),
  HabitEmoji('🌙', 'Sleep early'),
  HabitEmoji('✍️', 'Journal'),
  HabitEmoji('🎧', 'Listen'),
  HabitEmoji('🧹', 'Tidy up'),
  HabitEmoji('💊', 'Vitamins'),
];
