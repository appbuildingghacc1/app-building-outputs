import 'package:flutter/material.dart';

import '../utils/dates.dart';

/// Tonal accent palette used for habit avatars and highlights.
const List<Color> habitPalette = <Color>[
  Color(0xFF4F5BD5),
  Color(0xFF00696D),
  Color(0xFF8B5000),
  Color(0xFF9C4146),
  Color(0xFF3F6833),
  Color(0xFF4A5C92),
];

/// Emoji choices available when creating a habit.
const List<String> habitEmojis = <String>[
  '💧',
  '🏃',
  '📖',
  '🧘',
  '🌙',
  '🥗',
  '✍️',
  '🎯',
  '💪',
  '🌿',
  '☀️',
  '🎵',
];

DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.colorIndex,
    Set<String>? completedDates,
    DateTime? createdAt,
  })  : completedDates = completedDates ?? <String>{},
        createdAt = createdAt ?? DateTime.now();

  final String id;
  String name;
  String emoji;
  int colorIndex;
  final Set<String> completedDates;
  final DateTime createdAt;

  Color get color => habitPalette[colorIndex % habitPalette.length];

  bool isDoneOn(DateTime date) => completedDates.contains(dateKey(date));

  int get totalCompletions => completedDates.length;

  /// Consecutive completed days ending today, or ending yesterday when today
  /// is still open.
  int currentStreak(DateTime today) {
    var day = dateOnly(today);
    if (!isDoneOn(day)) {
      day = DateTime(day.year, day.month, day.day - 1);
    }
    var streak = 0;
    while (isDoneOn(day)) {
      streak++;
      day = DateTime(day.year, day.month, day.day - 1);
    }
    return streak;
  }

  int bestStreak() {
    if (completedDates.isEmpty) {
      return 0;
    }
    final days = completedDates.map(_parseKey).toList()..sort();
    var best = 1;
    var run = 1;
    for (var i = 1; i < days.length; i++) {
      final diff = days[i].difference(days[i - 1]).inDays;
      if (diff == 1) {
        run++;
        if (run > best) {
          best = run;
        }
      } else if (diff > 1) {
        run = 1;
      }
    }
    return best;
  }

  static DateTime _parseKey(String key) {
    final parts = key.split('-');
    return DateTime.utc(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }
}

class DayProgress {
  const DayProgress({required this.day, required this.done, required this.total});

  final DateTime day;
  final int done;
  final int total;

  double get ratio => total == 0 ? 0 : done / total;
}
