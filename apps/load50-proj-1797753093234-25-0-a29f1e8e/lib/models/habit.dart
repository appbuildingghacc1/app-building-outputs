import 'package:flutter/material.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
    required this.createdAt,
    Set<String>? completedDays,
  }) : completedDays = completedDays ?? <String>{};

  final String id;
  String name;
  String emoji;
  Color color;
  final DateTime createdAt;
  final Set<String> completedDays;

  static String dayKey(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  bool isDone(DateTime date) => completedDays.contains(dayKey(date));

  void setDone(DateTime date, bool done) {
    if (done) {
      completedDays.add(dayKey(date));
    } else {
      completedDays.remove(dayKey(date));
    }
  }

  int currentStreak(DateTime today) {
    var cursor = DateTime(today.year, today.month, today.day);
    if (!isDone(cursor)) {
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    var streak = 0;
    while (isDone(cursor)) {
      streak++;
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    return streak;
  }

  int completionsBetween(DateTime start, DateTime end) {
    var cursor = DateTime(start.year, start.month, start.day);
    final last = DateTime(end.year, end.month, end.day);
    var count = 0;
    while (!cursor.isAfter(last)) {
      if (isDone(cursor)) count++;
      cursor = DateTime(cursor.year, cursor.month, cursor.day + 1);
    }
    return count;
  }
}
