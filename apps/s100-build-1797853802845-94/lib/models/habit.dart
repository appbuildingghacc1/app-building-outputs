import 'package:flutter/material.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
    Set<String>? completedDays,
  }) : completedDays = completedDays ?? <String>{};

  final int id;
  String name;
  String emoji;
  Color color;
  final Set<String> completedDays;

  static String dateKey(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  bool isDoneOn(DateTime date) => completedDays.contains(dateKey(date));

  void setDoneOn(DateTime date, bool done) {
    final key = dateKey(date);
    if (done) {
      completedDays.add(key);
    } else {
      completedDays.remove(key);
    }
  }
}
