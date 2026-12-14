import 'package:flutter/widgets.dart';

DateTime dayOnly(DateTime date) => DateTime(date.year, date.month, date.day);

DateTime previousDay(DateTime date) =>
    DateTime(date.year, date.month, date.day - 1);

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.icon,
    Set<DateTime>? completions,
  }) : completions = completions ?? <DateTime>{};

  final String id;
  final String name;
  final IconData icon;
  final Set<DateTime> completions;

  bool isCompletedOn(DateTime date) => completions.contains(dayOnly(date));

  bool toggle(DateTime date) {
    final day = dayOnly(date);
    if (completions.remove(day)) {
      return false;
    }
    completions.add(day);
    return true;
  }

  int currentStreak(DateTime today) {
    var day = dayOnly(today);
    if (!isCompletedOn(day)) {
      day = previousDay(day);
    }
    var streak = 0;
    while (isCompletedOn(day)) {
      streak++;
      day = previousDay(day);
    }
    return streak;
  }
}
