import 'package:flutter/material.dart';

int _normalizeIndex(int index, int length) {
  if (index < 0) {
    return 0;
  }
  if (index >= length) {
    return length - 1;
  }
  return index;
}

@immutable
class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.iconIndex,
    required this.toneIndex,
    required this.weekdays,
    required this.createdAt,
  });

  final String id;
  final String name;
  final int iconIndex;
  final int toneIndex;
  final Set<int> weekdays;
  final DateTime createdAt;

  bool isScheduledOn(DateTime date) => weekdays.contains(date.weekday);

  Habit copyWith({
    String? name,
    int? iconIndex,
    int? toneIndex,
    Set<int>? weekdays,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      iconIndex: iconIndex ?? this.iconIndex,
      toneIndex: toneIndex ?? this.toneIndex,
      weekdays: weekdays ?? this.weekdays,
      createdAt: createdAt,
    );
  }
}

@immutable
class HabitDraft {
  const HabitDraft({
    required this.name,
    required this.iconIndex,
    required this.toneIndex,
    required this.weekdays,
  });

  final String name;
  final int iconIndex;
  final int toneIndex;
  final Set<int> weekdays;
}

@immutable
class HabitIconOption {
  const HabitIconOption(this.label, this.icon);

  final String label;
  final IconData icon;
}

abstract final class HabitIcons {
  static const List<HabitIconOption> options = <HabitIconOption>[
    HabitIconOption('Move', Icons.directions_run_rounded),
    HabitIconOption('Read', Icons.menu_book_rounded),
    HabitIconOption('Water', Icons.water_drop_rounded),
    HabitIconOption('Calm', Icons.self_improvement_rounded),
    HabitIconOption('Sleep', Icons.bedtime_rounded),
    HabitIconOption('Journal', Icons.edit_note_rounded),
    HabitIconOption('Nourish', Icons.restaurant_rounded),
    HabitIconOption('Create', Icons.palette_rounded),
    HabitIconOption('Music', Icons.music_note_rounded),
    HabitIconOption('Tidy', Icons.cleaning_services_rounded),
  ];

  static HabitIconOption at(int index) =>
      options[_normalizeIndex(index, options.length)];
}

@immutable
class HabitTone {
  const HabitTone({
    required this.name,
    required this.lightAccent,
    required this.lightContainer,
    required this.darkAccent,
    required this.darkContainer,
  });

  final String name;
  final Color lightAccent;
  final Color lightContainer;
  final Color darkAccent;
  final Color darkContainer;

  Color accent(Brightness brightness) =>
      brightness == Brightness.dark ? darkAccent : lightAccent;

  Color container(Brightness brightness) =>
      brightness == Brightness.dark ? darkContainer : lightContainer;

  Color onAccent(Brightness brightness) =>
      brightness == Brightness.dark ? const Color(0xFF10231A) : Colors.white;
}

abstract final class HabitTones {
  static const List<HabitTone> all = <HabitTone>[
    HabitTone(
      name: 'Forest',
      lightAccent: Color(0xFF2F6F4E),
      lightContainer: Color(0xFFD5EFDF),
      darkAccent: Color(0xFF8ADBB0),
      darkContainer: Color(0xFF1B4332),
    ),
    HabitTone(
      name: 'Amber',
      lightAccent: Color(0xFF8A5A00),
      lightContainer: Color(0xFFFFE7B8),
      darkAccent: Color(0xFFFFD27A),
      darkContainer: Color(0xFF4A3600),
    ),
    HabitTone(
      name: 'Coral',
      lightAccent: Color(0xFFB3402F),
      lightContainer: Color(0xFFFFDAD3),
      darkAccent: Color(0xFFFFB4A6),
      darkContainer: Color(0xFF5A1F16),
    ),
    HabitTone(
      name: 'Ocean',
      lightAccent: Color(0xFF19647E),
      lightContainer: Color(0xFFCDEBF5),
      darkAccent: Color(0xFF86D2EA),
      darkContainer: Color(0xFF0E3B4C),
    ),
    HabitTone(
      name: 'Violet',
      lightAccent: Color(0xFF6450A6),
      lightContainer: Color(0xFFE7DEFF),
      darkAccent: Color(0xFFCBBEFF),
      darkContainer: Color(0xFF392C66),
    ),
    HabitTone(
      name: 'Rose',
      lightAccent: Color(0xFF9C3F65),
      lightContainer: Color(0xFFFFD9E5),
      darkAccent: Color(0xFFFFB1CC),
      darkContainer: Color(0xFF5A233A),
    ),
  ];

  static HabitTone at(int index) => all[_normalizeIndex(index, all.length)];
}
