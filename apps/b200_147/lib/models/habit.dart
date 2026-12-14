import 'package:flutter/material.dart';

DateTime dateOnly(DateTime date) =>
    DateTime(date.year, date.month, date.day);

DateTime addDays(DateTime date, int days) =>
    DateTime(date.year, date.month, date.day + days);

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    Set<String>? completedDates,
  }) : completedDates = completedDates ?? <String>{};

  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final Set<String> completedDates;

  static String dateKey(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year.toString().padLeft(4, '0')}-$month-$day';
  }

  bool isDone(DateTime date) => completedDates.contains(dateKey(date));

  void toggle(DateTime date) {
    final key = dateKey(date);
    if (!completedDates.add(key)) {
      completedDates.remove(key);
    }
  }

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

  int completionsInLastDays(DateTime today, int days) {
    var count = 0;
    for (var i = 0; i < days; i++) {
      if (isDone(addDays(today, -i))) {
        count++;
      }
    }
    return count;
  }
}
