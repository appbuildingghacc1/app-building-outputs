import 'package:flutter/material.dart';

/// A stable key for a calendar day, independent of the time of day.
String dayKey(DateTime day) {
  final month = day.month.toString().padLeft(2, '0');
  final date = day.day.toString().padLeft(2, '0');
  return '${day.year.toString().padLeft(4, '0')}-$month-$date';
}

/// Strips the time portion from [day].
DateTime dateOnly(DateTime day) => DateTime(day.year, day.month, day.day);

/// Moves [day] by [offset] calendar days without relying on DST-sensitive
/// duration arithmetic.
DateTime addDays(DateTime day, int offset) =>
    DateTime(day.year, day.month, day.day + offset);

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
    Set<String>? completedDays,
  }) : _completedDays = completedDays ?? <String>{};

  final String id;
  String name;
  String emoji;
  Color color;
  final Set<String> _completedDays;

  Set<String> get completedDays => Set.unmodifiable(_completedDays);

  bool isDone(DateTime day) => _completedDays.contains(dayKey(day));

  /// Returns true when the day is now marked complete.
  bool toggle(DateTime day) {
    final key = dayKey(day);
    if (_completedDays.add(key)) {
      return true;
    }
    _completedDays.remove(key);
    return false;
  }

  int completionsIn(Iterable<DateTime> days) => days.where(isDone).length;

  /// Counts consecutive completed days ending today. An unchecked today is
  /// allowed: the streak still reflects yesterday's run until the day ends.
  int currentStreak(DateTime today) {
    var cursor = dateOnly(today);
    if (!isDone(cursor)) {
      cursor = addDays(cursor, -1);
    }
    var streak = 0;
    while (isDone(cursor)) {
      streak++;
      cursor = addDays(cursor, -1);
    }
    return streak;
  }
}
