import 'package:flutter/material.dart';

import '../utils/dates.dart';

@immutable
class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.note,
    required this.icon,
    required this.color,
    required this.createdOn,
    this.completedOn = const <String>{},
  });

  final String id;
  final String name;
  final String note;
  final IconData icon;
  final Color color;
  final DateTime createdOn;
  final Set<String> completedOn;

  String get detail => note.trim().isEmpty ? 'A small daily ritual' : note.trim();

  bool isDoneOn(DateTime day) => completedOn.contains(dayKey(day));

  bool isActiveOn(DateTime day) {
    final target = dateOnly(day);
    final start = dateOnly(createdOn);
    return !start.isAfter(target);
  }

  Habit copyWith({
    String? name,
    String? note,
    IconData? icon,
    Color? color,
    DateTime? createdOn,
    Set<String>? completedOn,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      note: note ?? this.note,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      createdOn: createdOn ?? this.createdOn,
      completedOn: completedOn ?? this.completedOn,
    );
  }
}

@immutable
class HabitDraft {
  const HabitDraft({
    required this.name,
    required this.note,
    required this.icon,
    required this.color,
  });

  final String name;
  final String note;
  final IconData icon;
  final Color color;
}
