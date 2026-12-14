import '../utils/day_utils.dart';

const List<int> habitPalette = [
  0xFF2E7D6B,
  0xFF4C6FFF,
  0xFFE07A3F,
  0xFF9C5BCB,
  0xFF2F9E44,
  0xFFD64572,
];

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.colorValue,
  });

  final String id;
  String name;
  String emoji;
  final int colorValue;
  final Set<String> completedDays = <String>{};

  bool isCompletedOn(DateTime day) => completedDays.contains(dayKey(day));

  void toggle(DateTime day) {
    final key = dayKey(day);
    if (!completedDays.add(key)) {
      completedDays.remove(key);
    }
  }

  int streakUpTo(DateTime day) {
    var cursor = startOfDay(day);
    var streak = 0;
    while (isCompletedOn(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }
}

class HabitDraft {
  const HabitDraft({required this.name, required this.emoji});

  final String name;
  final String emoji;
}
