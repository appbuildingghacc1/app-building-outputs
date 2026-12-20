import 'package:flutter/material.dart';

enum DayPart {
  morning('Morning', Icons.wb_twilight_rounded),
  afternoon('Afternoon', Icons.wb_sunny_outlined),
  evening('Evening', Icons.nights_stay_outlined),
  anytime('Anytime', Icons.all_inclusive_rounded);

  const DayPart(this.label, this.icon);

  final String label;
  final IconData icon;
}

const habitEmojiChoices = <String>[
  '🎯',
  '💧',
  '🏃',
  '📖',
  '🥗',
  '🧘',
  '🌙',
  '🧹',
  '✍️',
  '🚶',
  '💊',
  '☀️',
  '🎸',
  '🪥',
  '🧴',
  '💤',
];

const habitEmojiLabels = <String>[
  'Target',
  'Water',
  'Run',
  'Read',
  'Salad',
  'Meditate',
  'Moon',
  'Clean',
  'Write',
  'Walk',
  'Medicine',
  'Sun',
  'Guitar',
  'Toothbrush',
  'Lotion',
  'Sleep',
];

@immutable
class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.colorIndex,
    required this.part,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String emoji;
  final int colorIndex;
  final DayPart part;
  final DateTime createdAt;

  Habit copyWith({
    String? name,
    String? emoji,
    int? colorIndex,
    DayPart? part,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      emoji: emoji ?? this.emoji,
      colorIndex: colorIndex ?? this.colorIndex,
      part: part ?? this.part,
      createdAt: createdAt,
    );
  }
}
