import 'package:flutter/material.dart';

DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

DateTime addDays(DateTime day, int days) =>
    DateTime(day.year, day.month, day.day + days);

String dayKey(DateTime day) {
  final month = day.month.toString().padLeft(2, '0');
  final date = day.day.toString().padLeft(2, '0');
  return '${day.year.toString().padLeft(4, '0')}-$month-$date';
}

const List<String> _weekdayNames = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> _monthNames = <String>[
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

String weekdayName(DateTime day) => _weekdayNames[day.weekday - 1];

String weekdayInitial(DateTime day) => weekdayName(day).substring(0, 1);

String formatFullDate(DateTime day) =>
    '${weekdayName(day)}, ${_monthNames[day.month - 1]} ${day.day}';

String pluralDays(int count) => count == 1 ? '1 day' : '$count days';

String pluralHabits(int count) => count == 1 ? '1 habit' : '$count habits';

enum HabitGlyph {
  water(Icons.water_drop_outlined, 'Water'),
  move(Icons.directions_run_rounded, 'Move'),
  read(Icons.menu_book_outlined, 'Read'),
  calm(Icons.self_improvement_rounded, 'Calm'),
  sleep(Icons.bedtime_outlined, 'Sleep'),
  eat(Icons.restaurant_outlined, 'Eat well'),
  write(Icons.edit_note_rounded, 'Journal'),
  tidy(Icons.cleaning_services_outlined, 'Tidy');

  const HabitGlyph(this.icon, this.label);

  final IconData icon;
  final String label;
}

@immutable
class HabitAccent {
  const HabitAccent(this.label, this.light, this.dark);

  final String label;
  final Color light;
  final Color dark;

  Color resolve(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;
}

const List<HabitAccent> habitAccents = <HabitAccent>[
  HabitAccent('Indigo', Color(0xFF4F46E5), Color(0xFFB7B1FF)),
  HabitAccent('Teal', Color(0xFF0E7A68), Color(0xFF6FDCC1)),
  HabitAccent('Amber', Color(0xFFA8550A), Color(0xFFFFB77C)),
  HabitAccent('Rose', Color(0xFFB0325F), Color(0xFFFFB1C8)),
  HabitAccent('Blue', Color(0xFF1E63C4), Color(0xFFA9C7FF)),
  HabitAccent('Olive', Color(0xFF55701A), Color(0xFFB9D67F)),
];

@immutable
class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.glyph,
    required this.accentIndex,
    required this.createdOn,
  });

  final String id;
  final String name;
  final HabitGlyph glyph;
  final int accentIndex;
  final DateTime createdOn;

  HabitAccent get accent => habitAccents[accentIndex % habitAccents.length];

  Habit copyWith({
    String? name,
    HabitGlyph? glyph,
    int? accentIndex,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      glyph: glyph ?? this.glyph,
      accentIndex: accentIndex ?? this.accentIndex,
      createdOn: createdOn,
    );
  }
}

@immutable
class HabitDraft {
  const HabitDraft({
    required this.name,
    required this.glyph,
    required this.accentIndex,
  });

  final String name;
  final HabitGlyph glyph;
  final int accentIndex;
}

@immutable
class DayProgress {
  const DayProgress({
    required this.date,
    required this.done,
    required this.total,
  });

  final DateTime date;
  final int done;
  final int total;

  bool get isComplete => total > 0 && done == total;

  double? get rate => total == 0 ? null : done / total;
}

@immutable
class HabitRemoval {
  const HabitRemoval({
    required this.habit,
    required this.index,
    required this.completedDays,
  });

  final Habit habit;
  final int index;
  final Set<String> completedDays;
}
