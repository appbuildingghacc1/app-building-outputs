import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../theme/app_theme.dart';

class DayProgress {
  const DayProgress({
    required this.date,
    required this.completed,
    required this.total,
  });

  final DateTime date;
  final int completed;
  final int total;

  double get ratio => total == 0 ? 0 : completed / total;
}

class HabitStore extends ChangeNotifier {
  HabitStore();

  factory HabitStore.seeded() {
    final now = DateTime.now();
    final store = HabitStore();
    final waterDays = [0, 1, 2, 3, 5, 6];
    final readingDays = [1, 2, 4, 6];
    final walkDays = [2, 5];

    store._habits.addAll([
      Habit(
        id: 'seed-water',
        name: 'Drink water',
        icon: Icons.water_drop_rounded,
        color: HabitPalette.choices[1],
        completedDays:
            waterDays.map((offset) => dayKey(addDays(now, -offset))).toSet(),
      ),
      Habit(
        id: 'seed-read',
        name: 'Read 10 pages',
        icon: Icons.menu_book_rounded,
        color: HabitPalette.choices[3],
        completedDays:
            readingDays.map((offset) => dayKey(addDays(now, -offset))).toSet(),
      ),
      Habit(
        id: 'seed-walk',
        name: 'Evening walk',
        icon: Icons.directions_walk_rounded,
        color: HabitPalette.choices[2],
        completedDays:
            walkDays.map((offset) => dayKey(addDays(now, -offset))).toSet(),
      ),
    ]);
    return store;
  }

  final List<Habit> _habits = [];
  int _nextId = 1;

  List<Habit> get habits => List.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  Habit? habitById(String id) {
    for (final habit in _habits) {
      if (habit.id == id) return habit;
    }
    return null;
  }

  int completedToday(DateTime now) =>
      _habits.where((habit) => habit.isCompletedOn(now)).length;

  double todayProgress(DateTime now) =>
      _habits.isEmpty ? 0 : completedToday(now) / _habits.length;

  int get bestOverallStreak {
    var best = 0;
    for (final habit in _habits) {
      final streak = habit.bestStreak;
      if (streak > best) best = streak;
    }
    return best;
  }

  List<DayProgress> lastSevenDays(DateTime now) {
    final today = dateOnly(now);
    return List.generate(7, (index) {
      final date = addDays(today, index - 6);
      final completed =
          _habits.where((habit) => habit.isCompletedOn(date)).length;
      return DayProgress(
        date: date,
        completed: completed,
        total: _habits.length,
      );
    });
  }

  int weeklyCheckIns(DateTime now) {
    final start = addDays(dateOnly(now), -6);
    var total = 0;
    for (final habit in _habits) {
      total += habit.completionsInRange(start, 7);
    }
    return total;
  }

  int weeklyPossibleCheckIns() => _habits.length * 7;

  double weeklyCompletionRate(DateTime now) {
    final possible = weeklyPossibleCheckIns();
    if (possible == 0) return 0;
    return weeklyCheckIns(now) / possible;
  }

  Habit addHabit({
    required String name,
    required IconData icon,
    required Color color,
  }) {
    final habit = Habit(
      id: 'habit-${_nextId++}',
      name: name.trim(),
      icon: icon,
      color: color,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  bool updateHabit({
    required String id,
    required String name,
    required IconData icon,
    required Color color,
  }) {
    final habit = habitById(id);
    if (habit == null) return false;
    habit
      ..name = name.trim()
      ..icon = icon
      ..color = color;
    notifyListeners();
    return true;
  }

  bool deleteHabit(String id) {
    final before = _habits.length;
    _habits.removeWhere((habit) => habit.id == id);
    if (_habits.length == before) return false;
    notifyListeners();
    return true;
  }

  bool toggleHabitOn(String id, DateTime date) {
    final habit = habitById(id);
    if (habit == null) return false;
    final result = habit.toggle(date);
    notifyListeners();
    return result;
  }
}
