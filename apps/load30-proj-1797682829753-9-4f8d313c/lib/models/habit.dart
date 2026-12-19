import '../utils/dates.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.createdAt,
    Set<DateTime>? completedDays,
  }) : completedDays = completedDays ?? <DateTime>{};

  final String id;
  final String name;
  final String emoji;
  final DateTime createdAt;
  final Set<DateTime> completedDays;

  bool isDoneOn(DateTime date) => completedDays.contains(dateOnly(date));

  bool toggle(DateTime date) {
    final DateTime day = dateOnly(date);
    if (completedDays.remove(day)) {
      return false;
    }
    completedDays.add(day);
    return true;
  }

  int streakFor(DateTime today) {
    DateTime cursor = dateOnly(today);
    if (!completedDays.contains(cursor)) {
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    int streak = 0;
    while (completedDays.contains(cursor)) {
      streak += 1;
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    return streak;
  }

  int completionsInLast7(DateTime today) {
    int count = 0;
    for (int index = 0; index < 7; index += 1) {
      if (isDoneOn(DateTime(today.year, today.month, today.day - index))) {
        count += 1;
      }
    }
    return count;
  }
}
