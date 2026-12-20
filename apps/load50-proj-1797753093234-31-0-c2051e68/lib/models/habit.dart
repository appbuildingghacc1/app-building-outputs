import 'package:flutter/material.dart';

DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

String dayKey(DateTime date) {
  final String month = date.month.toString().padLeft(2, '0');
  final String day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.colorValue,
    Set<String>? completedDates,
  }) : completedDates = completedDates ?? <String>{};

  final String id;
  String name;
  String emoji;
  int colorValue;
  final Set<String> completedDates;

  Color get color => Color(colorValue);

  bool isCompletedOn(DateTime date) => completedDates.contains(dayKey(date));

  bool toggle(DateTime date) {
    final String key = dayKey(date);
    if (completedDates.remove(key)) {
      return false;
    }
    completedDates.add(key);
    return true;
  }

  void setCompleted(DateTime date, bool completed) {
    if (completed) {
      completedDates.add(dayKey(date));
    } else {
      completedDates.remove(dayKey(date));
    }
  }

  int streakFor(DateTime today) {
    DateTime cursor = dateOnly(today);
    if (!isCompletedOn(cursor)) {
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }

    int streak = 0;
    while (isCompletedOn(cursor)) {
      streak += 1;
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    return streak;
  }

  int completedIn(Iterable<DateTime> days) {
    return days.where(isCompletedOn).length;
  }

  int get totalCheckIns => completedDates.length;
}
