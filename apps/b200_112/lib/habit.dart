String dayKey(DateTime date) {
  final String month = date.month.toString().padLeft(2, '0');
  final String day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    Set<String>? completedDays,
  }) : completedDays = completedDays ?? <String>{};

  final int id;
  final String name;
  final String emoji;
  final Set<String> completedDays;

  bool isCompletedOn(DateTime date) => completedDays.contains(dayKey(date));

  bool get isCompletedToday => isCompletedOn(DateTime.now());
}
