import 'package:flutter/foundation.dart';

import '../models/habit.dart';
import '../utils/day_utils.dart';

class HabitStore extends ChangeNotifier {
  HabitStore() {
    _seed();
  }

  final List<Habit> _habits = <Habit>[];
  int _idCounter = 0;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  void _seed() {
    _seedHabit('Drink water', '💧', 0, const [0, 1, 2, 3]);
    _seedHabit('Morning run', '🏃', 2, const [1, 2]);
    _seedHabit('Read 20 minutes', '📚', 1, const [0, 1]);
    _seedHabit('Meditate', '🧘', 3, const [1, 2, 3, 4]);
  }

  void _seedHabit(String name, String emoji, int colorIndex, List<int> daysAgo) {
    final habit = Habit(
      id: 'seed-${_idCounter++}',
      name: name,
      emoji: emoji,
      colorValue: habitPalette[colorIndex % habitPalette.length],
    );
    final today = startOfDay(DateTime.now());
    for (final offset in daysAgo) {
      habit.completedDays.add(dayKey(today.subtract(Duration(days: offset))));
    }
    _habits.add(habit);
  }

  void addHabit({required String name, required String emoji}) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    _habits.add(
      Habit(
        id: 'habit-${_idCounter++}',
        name: trimmed,
        emoji: emoji,
        colorValue: habitPalette[_habits.length % habitPalette.length],
      ),
    );
    notifyListeners();
  }

  void updateHabit(String id, {required String name, required String emoji}) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    for (final habit in _habits) {
      if (habit.id == id) {
        habit.name = trimmed;
        habit.emoji = emoji;
        break;
      }
    }
    notifyListeners();
  }

  void deleteHabit(String id) {
    _habits.removeWhere((habit) => habit.id == id);
    notifyListeners();
  }

  void toggle(Habit habit, DateTime day) {
    habit.toggle(day);
    notifyListeners();
  }

  int completedCount(DateTime day) =>
      _habits.where((habit) => habit.isCompletedOn(day)).length;

  double progress(DateTime day) {
    if (_habits.isEmpty) {
      return 0;
    }
    return completedCount(day) / _habits.length;
  }

  bool allDone(DateTime day) =>
      _habits.isNotEmpty && completedCount(day) == _habits.length;
}
