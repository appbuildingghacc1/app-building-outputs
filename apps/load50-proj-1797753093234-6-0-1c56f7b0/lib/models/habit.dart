import 'package:flutter/material.dart';

import '../utils/dates.dart';

enum HabitTime { morning, afternoon, evening, anytime }

extension HabitTimeInfo on HabitTime {
  String get label {
    switch (this) {
      case HabitTime.morning:
        return 'Morning';
      case HabitTime.afternoon:
        return 'Afternoon';
      case HabitTime.evening:
        return 'Evening';
      case HabitTime.anytime:
        return 'Anytime';
    }
  }

  IconData get icon {
    switch (this) {
      case HabitTime.morning:
        return Icons.wb_twilight_rounded;
      case HabitTime.afternoon:
        return Icons.wb_sunny_rounded;
      case HabitTime.evening:
        return Icons.nights_stay_rounded;
      case HabitTime.anytime:
        return Icons.schedule_rounded;
    }
  }
}

@immutable
class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.time,
    required Set<int> weekdays,
    required this.createdAt,
  }) : weekdays = Set.unmodifiable(weekdays);

  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final HabitTime time;
  final Set<int> weekdays;
  final DateTime createdAt;

  bool get isEveryDay => weekdays.length == DateTime.daysPerWeek;

  String get scheduleLabel =>
      isEveryDay ? 'Every day' : formatWeekdayList(weekdays);

  bool isScheduledOn(DateTime date) => weekdays.contains(date.weekday);

  Habit copyWith({
    String? name,
    IconData? icon,
    Color? color,
    HabitTime? time,
    Set<int>? weekdays,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      time: time ?? this.time,
      weekdays: weekdays ?? this.weekdays,
      createdAt: createdAt,
    );
  }
}
