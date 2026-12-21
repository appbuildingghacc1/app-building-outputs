import 'package:flutter/material.dart';

import '../date_helpers.dart';

@immutable
class Habit {
  const Habit({
    required this.id,
    required this.title,
    required this.icon,
    required this.minutes,
    required this.createdAt,
    this.completedDates = const <String>{},
  });

  final String id;
  final String title;
  final IconData icon;
  final int minutes;
  final DateTime createdAt;
  final Set<String> completedDates;

  bool isCompletedOn(DateTime date) => completedDates.contains(dateKey(date));

  int completedInLastDays(DateTime today, int days) {
    var count = 0;
    for (var offset = 0; offset < days; offset++) {
      if (isCompletedOn(addDays(today, -offset))) {
        count++;
      }
    }
    return count;
  }

  Habit copyWith({
    String? title,
    IconData? icon,
    int? minutes,
    Set<String>? completedDates,
  }) {
    return Habit(
      id: id,
      title: title ?? this.title,
      icon: icon ?? this.icon,
      minutes: minutes ?? this.minutes,
      createdAt: createdAt,
      completedDates: completedDates ?? this.completedDates,
    );
  }
}

@immutable
class DayProgress {
  const DayProgress({
    required this.date,
    required this.completedHabits,
    required this.totalHabits,
    required this.minutes,
  });

  final DateTime date;
  final int completedHabits;
  final int totalHabits;
  final int minutes;

  double get fraction =>
      totalHabits == 0 ? 0 : completedHabits / totalHabits;
}
