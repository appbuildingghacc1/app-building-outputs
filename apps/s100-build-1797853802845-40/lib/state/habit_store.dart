import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../models/habit.dart';
import '../utils/dates.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({bool seed = true}) {
    if (seed) {
      _seed();
    }
  }

  final List<Habit> _habits = <Habit>[];
  int _nextId = 1;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get hasHabits => _habits.isNotEmpty;

  int get doneToday {
    final today = DateTime.now();
    return _habits.where((habit) => habit.isDoneOn(today)).length;
  }

  double get todayProgress {
    if (_habits.isEmpty) {
      return 0;
    }
    return doneToday / _habits.length;
  }

  int get totalCheckIns =>
      _habits.fold<int>(0, (sum, habit) => sum + habit.totalCheckIns);

  int get bestStreak => _habits.fold<int>(
        0,
        (best, habit) => math.max(best, longestStreak(habit)),
      );

  int get perfectDaysLast7 {
    if (_habits.isEmpty) {
      return 0;
    }
    return lastNDays(7)
        .where((day) => _habits.every((habit) => habit.isDoneOn(day)))
        .length;
  }

  double get weeklyAverage {
    if (_habits.isEmpty) {
      return 0;
    }
    final days = lastNDays(7);
    final total = days.fold<double>(
      0,
      (sum, day) => sum + completionRateForDay(day),
    );
    return total / days.length;
  }

  double completionRateForDay(DateTime day) {
    if (_habits.isEmpty) {
      return 0;
    }
    final done = _habits.where((habit) => habit.isDoneOn(day)).length;
    return done / _habits.length;
  }

  int completedOn(DateTime day) =>
      _habits.where((habit) => habit.isDoneOn(day)).length;

  bool isDone(Habit habit, DateTime day) => habit.isDoneOn(day);

  void toggleToday(Habit habit) {
    habit.setDone(DateTime.now(), !habit.isDoneOn(DateTime.now()));
    notifyListeners();
  }

  Habit addHabit({required String name, required String emoji}) {
    final habit = Habit(
      id: 'habit-${_nextId++}',
      name: name.trim(),
      emoji: emoji,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void updateHabit(Habit habit, {required String name, required String emoji}) {
    habit
      ..name = name.trim()
      ..emoji = emoji;
    notifyListeners();
  }

  void deleteHabit(Habit habit) {
    _habits.remove(habit);
    notifyListeners();
  }

  int currentStreak(Habit habit, {DateTime? now}) {
    var day = dateOnly(now ?? DateTime.now());
    if (!habit.isDoneOn(day)) {
      day = addDays(day, -1);
    }
    var streak = 0;
    while (habit.isDoneOn(day) && streak < 3660) {
      streak++;
      day = addDays(day, -1);
    }
    return streak;
  }

  int longestStreak(Habit habit) {
    if (habit.completions.isEmpty) {
      return 0;
    }
    final dates = habit.completions
        .map(parseDayKey)
        .whereType<DateTime>()
        .toList()
      ..sort();
    if (dates.isEmpty) {
      return 0;
    }
    var best = 1;
    var run = 1;
    for (var i = 1; i < dates.length; i++) {
      if (dates[i].difference(dates[i - 1]).inDays == 1) {
        run++;
      } else {
        run = 1;
      }
      if (run > best) {
        best = run;
      }
    }
    return best;
  }

  void _seed() {
    final today = dateOnly(DateTime.now());

    final water = Habit(
      id: 'habit-${_nextId++}',
      name: 'Drink water',
      emoji: '💧',
    );
    for (final offset in <int>[1, 2, 4, 5]) {
      water.setDone(addDays(today, -offset), true);
    }

    final read = Habit(
      id: 'habit-${_nextId++}',
      name: 'Read 10 pages',
      emoji: '📖',
    );
    for (final offset in <int>[0, 1, 3, 4]) {
      read.setDone(addDays(today, -offset), true);
    }

    final walk = Habit(
      id: 'habit-${_nextId++}',
      name: 'Walk outside',
      emoji: '🚶',
    );
    for (final offset in <int>[1, 2, 3, 5, 6]) {
      walk.setDone(addDays(today, -offset), true);
    }

    _habits.addAll(<Habit>[water, read, walk]);
  }
}
