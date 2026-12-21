DateTime dayOnly(DateTime date) => DateTime(date.year, date.month, date.day);

DateTime addDays(DateTime date, int days) =>
    DateTime(date.year, date.month, date.day + days);

String dateKey(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.createdAt,
    Set<String>? completedDays,
  }) : completedDays = completedDays ?? <String>{};

  final String id;
  String name;
  String emoji;
  final DateTime createdAt;
  final Set<String> completedDays;

  bool isCompletedOn(DateTime day) => completedDays.contains(dateKey(day));

  int get totalCheckIns => completedDays.length;

  /// Consecutive completed days ending today, or yesterday when today's
  /// check-in has not happened yet.
  int streakAsOf(DateTime today) {
    var cursor = dayOnly(today);
    if (!isCompletedOn(cursor)) {
      cursor = addDays(cursor, -1);
    }
    var streak = 0;
    while (isCompletedOn(cursor)) {
      streak++;
      cursor = addDays(cursor, -1);
    }
    return streak;
  }

  int completionsOn(DateTime day) => isCompletedOn(day) ? 1 : 0;
}
