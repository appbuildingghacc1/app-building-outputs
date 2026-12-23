import 'package:flutter/material.dart';

enum HabitPeriod { morning, afternoon, evening }

extension HabitPeriodX on HabitPeriod {
  String get label {
    switch (this) {
      case HabitPeriod.morning:
        return 'Morning';
      case HabitPeriod.afternoon:
        return 'Afternoon';
      case HabitPeriod.evening:
        return 'Evening';
    }
  }

  IconData get icon {
    switch (this) {
      case HabitPeriod.morning:
        return Icons.wb_twilight_rounded;
      case HabitPeriod.afternoon:
        return Icons.wb_sunny_outlined;
      case HabitPeriod.evening:
        return Icons.nights_stay_outlined;
    }
  }
}

class HabitIconOption {
  const HabitIconOption(this.icon, this.label);

  final IconData icon;
  final String label;
}

const List<HabitIconOption> habitIconOptions = [
  HabitIconOption(Icons.water_drop_rounded, 'Water'),
  HabitIconOption(Icons.self_improvement_rounded, 'Calm mind'),
  HabitIconOption(Icons.directions_walk_rounded, 'Walk'),
  HabitIconOption(Icons.menu_book_rounded, 'Read'),
  HabitIconOption(Icons.bedtime_rounded, 'Bedtime'),
  HabitIconOption(Icons.edit_note_rounded, 'Journal'),
  HabitIconOption(Icons.restaurant_rounded, 'Meal'),
  HabitIconOption(Icons.flag_rounded, 'Goal'),
];

String formatStreak(int days) {
  if (days <= 0) {
    return 'No streak yet';
  }
  if (days == 1) {
    return '1 day streak';
  }
  return '$days day streak';
}

class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.period,
  });

  final String id;
  final String name;
  final IconData icon;
  final HabitPeriod period;

  Habit copyWith({
    String? name,
    IconData? icon,
    HabitPeriod? period,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      period: period ?? this.period,
    );
  }
}

class HabitRemoval {
  const HabitRemoval({
    required this.habit,
    required this.index,
    required this.completedDates,
  });

  final Habit habit;
  final int index;
  final Set<String> completedDates;
}
