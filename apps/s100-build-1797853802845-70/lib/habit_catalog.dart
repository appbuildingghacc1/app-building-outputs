import 'package:flutter/material.dart';

@immutable
class HabitIconOption {
  const HabitIconOption(this.icon, this.label);

  final IconData icon;
  final String label;
}

@immutable
class HabitColorOption {
  const HabitColorOption(this.label, this.color);

  final String label;
  final Color color;
}

const List<HabitIconOption> habitIconOptions = [
  HabitIconOption(Icons.air_rounded, 'Breathe'),
  HabitIconOption(Icons.directions_walk_rounded, 'Walk'),
  HabitIconOption(Icons.local_cafe_rounded, 'Tea break'),
  HabitIconOption(Icons.edit_note_rounded, 'Journal'),
  HabitIconOption(Icons.self_improvement_rounded, 'Meditate'),
  HabitIconOption(Icons.menu_book_rounded, 'Read'),
  HabitIconOption(Icons.bedtime_rounded, 'Wind down'),
  HabitIconOption(Icons.water_drop_rounded, 'Drink water'),
];

const List<HabitColorOption> habitColorOptions = [
  HabitColorOption('Teal', Color(0xFF2E7D6B)),
  HabitColorOption('Ocean', Color(0xFF3A6EA5)),
  HabitColorOption('Amber', Color(0xFFA86412)),
  HabitColorOption('Violet', Color(0xFF6E56B8)),
  HabitColorOption('Rose', Color(0xFFB04F6E)),
  HabitColorOption('Forest', Color(0xFF4B7B3F)),
];
