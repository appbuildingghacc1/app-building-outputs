import 'package:flutter/material.dart';

import '../utils/date_helpers.dart';

/// A single habit the user wants to check off each day.
///
/// Completion history is kept in memory as a set of day keys, which keeps
/// lookups for streaks and the weekly overview cheap.
class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
    Set<String>? completedDates,
  }) : completedDates = {...?completedDates};

  final String id;
  String name;
  String emoji;
  Color color;
  final Set<String> completedDates;

  bool isDoneOn(DateTime date) => completedDates.contains(dateKey(date));

  void toggle(DateTime date) {
    final key = dateKey(date);
    if (!completedDates.remove(key)) {
      completedDates.add(key);
    }
  }

  /// Consecutive days completed up to today. If today is not done yet the
  /// streak is still counted from yesterday so it does not "break" mid-day.
  int currentStreak(DateTime today) {
    var day = dayOnly(today);
    if (!completedDates.contains(dateKey(day))) {
      day = previousDay(day);
      if (!completedDates.contains(dateKey(day))) {
        return 0;
      }
    }
    var streak = 0;
    while (completedDates.contains(dateKey(day))) {
      streak++;
      day = previousDay(day);
    }
    return streak;
  }
}
