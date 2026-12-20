import 'package:flutter/material.dart';

String dayKey(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year.toString().padLeft(4, '0')}-$month-$day';
}

DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

DateTime addDays(DateTime date, int days) =>
    DateTime(date.year, date.month, date.day + days);

DateTime? _parseDayKey(String key) {
  final parts = key.split('-');
  if (parts.length != 3) return null;
  final year = int.tryParse(parts[0]);
  final month = int.tryParse(parts[1]);
  final day = int.tryParse(parts[2]);
  if (year == null || month == null || day == null) return null;
  return DateTime(year, month, day);
}

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    Set<String>? completedDays,
  }) : completedDays = {...?completedDays};

  final String id;
  String name;
  IconData icon;
  Color color;
  final Set<String> completedDays;

  bool isCompletedOn(DateTime date) => completedDays.contains(dayKey(date));

  void setCompleted(DateTime date, bool value) {
    final key = dayKey(date);
    if (value) {
      completedDays.add(key);
    } else {
      completedDays.remove(key);
    }
  }

  bool toggle(DateTime date) {
    final key = dayKey(date);
    if (completedDays.contains(key)) {
      completedDays.remove(key);
      return false;
    }
    completedDays.add(key);
    return true;
  }

  int currentStreak(DateTime now) {
    var cursor = dateOnly(now);
    if (!isCompletedOn(cursor)) {
      cursor = addDays(cursor, -1);
    }
    var streak = 0;
    while (isCompletedOn(cursor)) {
      streak++;
      cursor = addDays(cursor, -1);
    }
    return streak;
  }

  int get bestStreak {
    final dates = completedDays.map(_parseDayKey).whereType<DateTime>().toList()
      ..sort();
    if (dates.isEmpty) return 0;

    var best = 1;
    var run = 1;
    for (var i = 1; i < dates.length; i++) {
      final expectedNext = addDays(dates[i - 1], 1);
      if (dayKey(dates[i]) == dayKey(expectedNext)) {
        run++;
        if (run > best) best = run;
      } else {
        run = 1;
      }
    }
    return best;
  }

  int completionsInRange(DateTime start, int days) {
    var count = 0;
    for (var i = 0; i < days; i++) {
      if (isCompletedOn(addDays(start, i))) count++;
    }
    return count;
  }

  int get totalCompletions => completedDays.length;
}
