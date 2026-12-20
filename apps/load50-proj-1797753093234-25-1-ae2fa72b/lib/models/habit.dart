import 'package:flutter/foundation.dart';

DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

DateTime previousDay(DateTime day) =>
    DateTime(day.year, day.month, day.day - 1);

String dayKey(DateTime day) {
  final normalized = dateOnly(day);
  final month = normalized.month.toString().padLeft(2, '0');
  final date = normalized.day.toString().padLeft(2, '0');
  return '${normalized.year}-$month-$date';
}

@immutable
class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.createdAt,
    Iterable<DateTime>? completedOn,
  }) : completedDates = {
          for (final day in completedOn ?? const <DateTime>[]) dayKey(day),
        };

  final String id;
  final String name;
  final String emoji;
  final DateTime createdAt;
  final Set<String> completedDates;

  bool isDone(DateTime day) => completedDates.contains(dayKey(day));

  int streak(DateTime today) {
    var cursor = dateOnly(today);
    if (!isDone(cursor)) {
      cursor = previousDay(cursor);
      if (!isDone(cursor)) {
        return 0;
      }
    }
    var count = 0;
    while (isDone(cursor)) {
      count += 1;
      cursor = previousDay(cursor);
    }
    return count;
  }

  int completionsInLast(DateTime today, int days) {
    var count = 0;
    for (var offset = 0; offset < days; offset += 1) {
      final day = DateTime(today.year, today.month, today.day - offset);
      if (isDone(day)) {
        count += 1;
      }
    }
    return count;
  }

  List<bool> weekHistory(DateTime today) {
    return [
      for (var offset = 6; offset >= 0; offset -= 1)
        isDone(DateTime(today.year, today.month, today.day - offset)),
    ];
  }
}

@immutable
class DaySummary {
  const DaySummary({
    required this.day,
    required this.completed,
    required this.total,
  });

  final DateTime day;
  final int completed;
  final int total;

  double get ratio => total == 0 ? 0 : completed / total;
}
