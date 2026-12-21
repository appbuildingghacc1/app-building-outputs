import 'package:flutter/material.dart';

/// A single habit and the days on which it was completed.
///
/// Days are stored as date-only [DateTime] values so comparisons are stable
/// regardless of the time of day.
class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
    required this.createdAt,
    Set<DateTime>? completedDays,
  }) : _completedDays = completedDays ?? <DateTime>{};

  final String id;
  String name;
  String emoji;
  Color color;
  final DateTime createdAt;

  final Set<DateTime> _completedDays;

  static DateTime dayKey(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  static DateTime shift(DateTime day, int days) =>
      DateTime(day.year, day.month, day.day + days);

  Set<DateTime> get completedDays => Set.unmodifiable(_completedDays);

  bool isDone(DateTime day) => _completedDays.contains(dayKey(day));

  void setDone(DateTime day, bool done) {
    if (done) {
      _completedDays.add(dayKey(day));
    } else {
      _completedDays.remove(dayKey(day));
    }
  }

  /// Consecutive completed days ending today. If today is still open the
  /// streak is measured up to yesterday so the number does not collapse
  /// before the day is over.
  int streakOn(DateTime today) {
    var cursor = dayKey(today);
    if (!isDone(cursor)) {
      cursor = shift(cursor, -1);
    }
    var streak = 0;
    while (isDone(cursor)) {
      streak++;
      cursor = shift(cursor, -1);
    }
    return streak;
  }

  int completionsBetween(DateTime start, int days) {
    var total = 0;
    for (var i = 0; i < days; i++) {
      if (isDone(shift(start, i))) total++;
    }
    return total;
  }

  Habit copyWith({String? name, String? emoji, Color? color}) {
    return Habit(
      id: id,
      name: name ?? this.name,
      emoji: emoji ?? this.emoji,
      color: color ?? this.color,
      createdAt: createdAt,
      completedDays: _completedDays,
    );
  }
}
