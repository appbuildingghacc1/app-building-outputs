import 'package:flutter/material.dart';

@immutable
class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
    this.completions = const <String>{},
  });

  final String id;
  final String name;
  final String emoji;
  final Color color;
  final Set<String> completions;

  static String dayKey(DateTime day) {
    final y = day.year.toString().padLeft(4, '0');
    final m = day.month.toString().padLeft(2, '0');
    final d = day.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  bool isDoneOn(DateTime day) => completions.contains(dayKey(day));

  int get streak {
    final today = DateTime.now();
    var cursor = isDoneOn(today)
        ? DateTime(today.year, today.month, today.day)
        : DateTime(today.year, today.month, today.day - 1);
    var count = 0;
    while (isDoneOn(cursor)) {
      count++;
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    return count;
  }

  int get totalCompletions => completions.length;

  Habit copyWith({
    String? name,
    String? emoji,
    Color? color,
    Set<String>? completions,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      emoji: emoji ?? this.emoji,
      color: color ?? this.color,
      completions: completions ?? this.completions,
    );
  }
}
