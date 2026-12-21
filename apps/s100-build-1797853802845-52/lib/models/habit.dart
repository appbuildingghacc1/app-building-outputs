import 'package:flutter/material.dart';

import '../utils/date_utils.dart';

enum HabitPeriod {
  morning('Morning', Icons.wb_sunny_rounded),
  afternoon('Afternoon', Icons.light_mode_rounded),
  evening('Evening', Icons.bedtime_rounded),
  anytime('Anytime', Icons.schedule_rounded);

  const HabitPeriod(this.label, this.icon);

  final String label;
  final IconData icon;
}

class HabitIconOption {
  const HabitIconOption(this.icon, this.label);

  final IconData icon;
  final String label;
}

class HabitAccentOption {
  const HabitAccentOption(this.name, this.color);

  final String name;
  final Color color;
}

const List<HabitIconOption> habitIcons = <HabitIconOption>[
  HabitIconOption(Icons.air_rounded, 'Breathing'),
  HabitIconOption(Icons.water_drop_rounded, 'Water'),
  HabitIconOption(Icons.directions_walk_rounded, 'Walk'),
  HabitIconOption(Icons.self_improvement_rounded, 'Mindfulness'),
  HabitIconOption(Icons.edit_note_rounded, 'Journal'),
  HabitIconOption(Icons.bedtime_rounded, 'Sleep'),
  HabitIconOption(Icons.spa_rounded, 'Self care'),
  HabitIconOption(Icons.music_note_rounded, 'Music'),
  HabitIconOption(Icons.menu_book_rounded, 'Reading'),
  HabitIconOption(Icons.favorite_rounded, 'Kindness'),
  HabitIconOption(Icons.wb_sunny_rounded, 'Daylight'),
  HabitIconOption(Icons.phonelink_off_rounded, 'Unplug'),
  HabitIconOption(Icons.restaurant_rounded, 'Meal'),
  HabitIconOption(Icons.brush_rounded, 'Create'),
];

const List<HabitAccentOption> habitAccents = <HabitAccentOption>[
  HabitAccentOption('Teal', Color(0xFF00897B)),
  HabitAccentOption('Blue', Color(0xFF3F6FD8)),
  HabitAccentOption('Green', Color(0xFF3E9B5F)),
  HabitAccentOption('Violet', Color(0xFF7A5AF8)),
  HabitAccentOption('Amber', Color(0xFFD9822B)),
  HabitAccentOption('Rose', Color(0xFFD25B7A)),
];

class Habit {
  Habit({
    required this.id,
    required this.title,
    required this.note,
    required this.icon,
    required this.accent,
    required this.period,
    required this.createdOn,
    Set<int>? completedDays,
  }) : completedDays = completedDays ?? <int>{};

  final String id;
  String title;
  String note;
  IconData icon;
  Color accent;
  HabitPeriod period;
  final DateTime createdOn;
  final Set<int> completedDays;

  bool isCompletedOn(DateTime day) => completedDays.contains(dayKey(day));
}
