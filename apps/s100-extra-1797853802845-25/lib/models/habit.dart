import 'package:flutter/material.dart';

const List<Color> habitPalette = <Color>[
  Color(0xFF2F6B4F),
  Color(0xFF1E5F8A),
  Color(0xFF8A5A1E),
  Color(0xFF7A3E8A),
  Color(0xFF9B3B3B),
  Color(0xFF2F6F7A),
];

const List<String> habitEmojis = <String>[
  '💧',
  '🏃',
  '📖',
  '🌙',
  '🧘',
  '🥗',
  '✍️',
  '🎯',
  '🎸',
  '🧹',
  '☀️',
  '💊',
];

DateTime dayKey(DateTime value) =>
    DateTime(value.year, value.month, value.day);

DateTime addDays(DateTime value, int days) =>
    DateTime(value.year, value.month, value.day + days);

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
    DateTime? createdAt,
    Set<DateTime>? completions,
  })  : createdAt = createdAt ?? DateTime.now(),
        completions = completions ?? <DateTime>{};

  final String id;
  String name;
  String emoji;
  Color color;
  final DateTime createdAt;
  final Set<DateTime> completions;

  bool isDoneOn(DateTime day) => completions.contains(dayKey(day));

  void toggle(DateTime day) {
    final DateTime key = dayKey(day);
    if (!completions.remove(key)) {
      completions.add(key);
    }
  }

  int streakOn(DateTime today) {
    DateTime cursor = dayKey(today);
    if (!isDoneOn(cursor)) {
      cursor = addDays(cursor, -1);
    }
    int count = 0;
    while (isDoneOn(cursor)) {
      count++;
      cursor = addDays(cursor, -1);
    }
    return count;
  }

  int completionsInRange(DateTime start, DateTime end) {
    int count = 0;
    DateTime cursor = dayKey(start);
    final DateTime last = dayKey(end);
    while (!cursor.isAfter(last)) {
      if (completions.contains(cursor)) {
        count++;
      }
      cursor = addDays(cursor, 1);
    }
    return count;
  }
}
