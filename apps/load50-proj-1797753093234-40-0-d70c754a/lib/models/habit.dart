import 'package:flutter/material.dart';

enum HabitAccent { emerald, sky, amber, rose, violet, teal }

extension HabitAccentStyle on HabitAccent {
  String get label {
    switch (this) {
      case HabitAccent.emerald:
        return 'Emerald';
      case HabitAccent.sky:
        return 'Sky';
      case HabitAccent.amber:
        return 'Amber';
      case HabitAccent.rose:
        return 'Rose';
      case HabitAccent.violet:
        return 'Violet';
      case HabitAccent.teal:
        return 'Teal';
    }
  }

  Color container(Brightness brightness) {
    switch ((this, brightness)) {
      case (HabitAccent.emerald, Brightness.light):
        return const Color(0xFFC4F2DD);
      case (HabitAccent.emerald, Brightness.dark):
        return const Color(0xFF00513E);
      case (HabitAccent.sky, Brightness.light):
        return const Color(0xFFCFE8FF);
      case (HabitAccent.sky, Brightness.dark):
        return const Color(0xFF004B73);
      case (HabitAccent.amber, Brightness.light):
        return const Color(0xFFFFE2A8);
      case (HabitAccent.amber, Brightness.dark):
        return const Color(0xFF5C4300);
      case (HabitAccent.rose, Brightness.light):
        return const Color(0xFFFFD9E0);
      case (HabitAccent.rose, Brightness.dark):
        return const Color(0xFF7A2941);
      case (HabitAccent.violet, Brightness.light):
        return const Color(0xFFE8DDFF);
      case (HabitAccent.violet, Brightness.dark):
        return const Color(0xFF4B3775);
      case (HabitAccent.teal, Brightness.light):
        return const Color(0xFFC6F1F4);
      case (HabitAccent.teal, Brightness.dark):
        return const Color(0xFF004F57);
    }
  }

  Color onContainer(Brightness brightness) {
    switch ((this, brightness)) {
      case (HabitAccent.emerald, Brightness.light):
        return const Color(0xFF00382A);
      case (HabitAccent.emerald, Brightness.dark):
        return const Color(0xFFC4F2DD);
      case (HabitAccent.sky, Brightness.light):
        return const Color(0xFF003353);
      case (HabitAccent.sky, Brightness.dark):
        return const Color(0xFFCFE8FF);
      case (HabitAccent.amber, Brightness.light):
        return const Color(0xFF3F2E00);
      case (HabitAccent.amber, Brightness.dark):
        return const Color(0xFFFFE2A8);
      case (HabitAccent.rose, Brightness.light):
        return const Color(0xFF4F0D22);
      case (HabitAccent.rose, Brightness.dark):
        return const Color(0xFFFFD9E0);
      case (HabitAccent.violet, Brightness.light):
        return const Color(0xFF2C1A52);
      case (HabitAccent.violet, Brightness.dark):
        return const Color(0xFFE8DDFF);
      case (HabitAccent.teal, Brightness.light):
        return const Color(0xFF00363C);
      case (HabitAccent.teal, Brightness.dark):
        return const Color(0xFFC6F1F4);
    }
  }
}

class HabitIconOption {
  const HabitIconOption(this.icon, this.label);

  final IconData icon;
  final String label;
}

const List<HabitIconOption> habitIconOptions = <HabitIconOption>[
  HabitIconOption(Icons.water_drop_rounded, 'Water'),
  HabitIconOption(Icons.directions_walk_rounded, 'Walk'),
  HabitIconOption(Icons.menu_book_rounded, 'Read'),
  HabitIconOption(Icons.self_improvement_rounded, 'Meditate'),
  HabitIconOption(Icons.fitness_center_rounded, 'Workout'),
  HabitIconOption(Icons.restaurant_rounded, 'Eat well'),
  HabitIconOption(Icons.bedtime_rounded, 'Sleep'),
  HabitIconOption(Icons.edit_note_rounded, 'Journal'),
  HabitIconOption(Icons.savings_rounded, 'Save money'),
  HabitIconOption(Icons.spa_rounded, 'Self care'),
];

String habitIconLabel(IconData icon) {
  for (final option in habitIconOptions) {
    if (option.icon == icon) {
      return option.label;
    }
  }
  return 'Habit';
}

class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.cue,
    required this.icon,
    required this.accent,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String cue;
  final IconData icon;
  final HabitAccent accent;
  final DateTime createdAt;

  Habit copyWith({
    String? name,
    String? cue,
    IconData? icon,
    HabitAccent? accent,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      cue: cue ?? this.cue,
      icon: icon ?? this.icon,
      accent: accent ?? this.accent,
      createdAt: createdAt,
    );
  }
}
