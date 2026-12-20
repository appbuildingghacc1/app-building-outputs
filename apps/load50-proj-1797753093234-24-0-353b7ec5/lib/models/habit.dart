import 'package:flutter/material.dart';

String dayKey(DateTime day) {
  final DateTime local = DateTime(day.year, day.month, day.day);
  final String month = local.month.toString().padLeft(2, '0');
  final String date = local.day.toString().padLeft(2, '0');
  return '${local.year}-$month-$date';
}

DateTime dateOnly(DateTime day) => DateTime(day.year, day.month, day.day);

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.icon,
    DateTime? createdAt,
    Set<String>? completions,
  })  : createdAt = createdAt ?? DateTime.now(),
        completions = completions ?? <String>{};

  final String id;
  final String name;
  final IconData icon;
  final DateTime createdAt;
  final Set<String> completions;

  bool isDoneOn(DateTime day) => completions.contains(dayKey(day));

  int streak({DateTime? now}) {
    final DateTime today = dateOnly(now ?? DateTime.now());
    DateTime cursor = today;
    if (!isDoneOn(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    int count = 0;
    while (isDoneOn(cursor)) {
      count += 1;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return count;
  }
}
