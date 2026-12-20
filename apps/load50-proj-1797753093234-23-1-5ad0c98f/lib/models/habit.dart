import 'package:flutter/material.dart';

@immutable
class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
  });

  final String id;
  final String name;
  final String emoji;
  final Color color;

  Habit copyWith({String? name, String? emoji, Color? color}) {
    return Habit(
      id: id,
      name: name ?? this.name,
      emoji: emoji ?? this.emoji,
      color: color ?? this.color,
    );
  }
}

@immutable
class DayStat {
  const DayStat({required this.date, required this.done, required this.total});

  final DateTime date;
  final int done;
  final int total;

  double get progress => total == 0 ? 0 : done / total;
}
