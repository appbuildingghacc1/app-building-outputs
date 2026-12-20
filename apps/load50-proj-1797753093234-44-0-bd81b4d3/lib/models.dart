import 'package:flutter/material.dart';

enum HabitPeriod { morning, afternoon, evening, anytime }

extension HabitPeriodDetails on HabitPeriod {
  String get label {
    switch (this) {
      case HabitPeriod.morning:
        return 'Morning';
      case HabitPeriod.afternoon:
        return 'Afternoon';
      case HabitPeriod.evening:
        return 'Evening';
      case HabitPeriod.anytime:
        return 'Anytime';
    }
  }

  IconData get icon {
    switch (this) {
      case HabitPeriod.morning:
        return Icons.free_breakfast_outlined;
      case HabitPeriod.afternoon:
        return Icons.wb_sunny_outlined;
      case HabitPeriod.evening:
        return Icons.nights_stay_outlined;
      case HabitPeriod.anytime:
        return Icons.schedule_rounded;
    }
  }
}

String dayKey(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year.toString().padLeft(4, '0')}-$month-$day';
}

DateTime dayOnly(DateTime date) => DateTime(date.year, date.month, date.day);

@immutable
class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.period,
    required Set<String> completedDates,
    required this.createdAt,
  }) : completedDates = Set.unmodifiable(completedDates);

  final String id;
  final String name;
  final IconData icon;
  final HabitPeriod period;
  final Set<String> completedDates;
  final DateTime createdAt;

  bool isCompletedOn(DateTime date) => completedDates.contains(dayKey(date));

  Habit copyWith({
    String? name,
    IconData? icon,
    HabitPeriod? period,
    Set<String>? completedDates,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      period: period ?? this.period,
      completedDates: completedDates ?? this.completedDates,
      createdAt: createdAt,
    );
  }
}

@immutable
class DayProgress {
  const DayProgress({
    required this.date,
    required this.completed,
    required this.total,
  });

  final DateTime date;
  final int completed;
  final int total;

  double get ratio => total == 0 ? 0 : completed / total;
}

@immutable
class HabitRemoval {
  const HabitRemoval({required this.habit, required this.index});

  final Habit habit;
  final int index;
}
