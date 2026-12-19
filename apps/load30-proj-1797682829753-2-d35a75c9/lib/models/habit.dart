import 'package:flutter/material.dart';

/// A single daily practice the user wants to repeat.
class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.colorIndex,
  });

  final String id;
  String name;
  IconData icon;
  int colorIndex;
}

/// The visual building blocks offered when creating a habit.
class HabitPalette {
  const HabitPalette._();

  static const List<Color> colors = <Color>[
    Color(0xFF4F5BD5),
    Color(0xFF0E7C6B),
    Color(0xFFB2570E),
    Color(0xFFB03A64),
    Color(0xFF2A6BC7),
    Color(0xFF4F7D22),
  ];

  static const List<IconData> icons = <IconData>[
    Icons.water_drop_outlined,
    Icons.directions_run_rounded,
    Icons.menu_book_outlined,
    Icons.self_improvement_rounded,
    Icons.bedtime_outlined,
    Icons.fitness_center_rounded,
    Icons.spa_outlined,
    Icons.edit_note_rounded,
    Icons.local_cafe_outlined,
    Icons.eco_outlined,
    Icons.music_note_outlined,
    Icons.savings_outlined,
  ];

  /// Habit accents are lightened in dark mode so they stay legible.
  static Color accent(BuildContext context, int colorIndex) {
    final base = colors[colorIndex % colors.length];
    return Theme.of(context).brightness == Brightness.light
        ? base
        : Color.lerp(base, Colors.white, 0.45)!;
  }

  static Color soft(BuildContext context, int colorIndex) {
    final base = colors[colorIndex % colors.length];
    return Theme.of(context).brightness == Brightness.light
        ? base.withValues(alpha: 0.13)
        : base.withValues(alpha: 0.26);
  }
}
