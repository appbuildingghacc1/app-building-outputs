import 'package:flutter/material.dart';

import '../models/habit.dart';

class DayProgress {
  const DayProgress({
    required this.date,
    required this.done,
    required this.total,
  });

  final DateTime date;
  final int done;
  final int total;

  double get ratio => total == 0 ? 0 : done / total;
}

class HabitStore extends ChangeNotifier {
  final List<Habit> _habits = <Habit>[];
  bool _isLoading = true;
  int _nextId = 0;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);
  bool get isLoading => _isLoading;
  DateTime get today => DateUtils.dateOnly(DateTime.now());

  Future<void> load() async {
    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (_habits.isNotEmpty) {
      return;
    }
    _seed();
    _isLoading = false;
    notifyListeners();
  }

  void _seed() {
    final base = today;

    final stretch = Habit(
      id: _nextId++,
      name: 'Morning stretch',
      emoji: '🧘',
      color: const Color(0xFF2F7D6B),
    );
    for (final daysAgo in <int>[1, 2, 3]) {
      stretch.completedDays
          .add(Habit.dateKey(base.subtract(Duration(days: daysAgo))));
    }

    final read = Habit(
      id: _nextId++,
      name: 'Read 10 pages',
      emoji: '📖',
      color: const Color(0xFF4F63C7),
    );
    for (final daysAgo in <int>[0, 1, 2, 4]) {
      read.completedDays
          .add(Habit.dateKey(base.subtract(Duration(days: daysAgo))));
    }

    final water = Habit(
      id: _nextId++,
      name: 'Drink water',
      emoji: '💧',
      color: const Color(0xFF2E7BC4),
    );
    for (final daysAgo in <int>[0, 1]) {
      water.completedDays
          .add(Habit.dateKey(base.subtract(Duration(days: daysAgo))));
    }

    final walk = Habit(
      id: _nextId++,
      name: 'Evening walk',
      emoji: '🚶',
      color: const Color(0xFFB46A1F),
    );
    for (final daysAgo in <int>[3, 5]) {
      walk.completedDays
          .add(Habit.dateKey(base.subtract(Duration(days: daysAgo))));
    }

    _habits.addAll(<Habit>[stretch, read, water, walk]);
  }

  int doneCountFor(DateTime date) =>
      _habits.where((Habit habit) => habit.isDoneOn(date)).length;

  double completionFor(DateTime date) {
    if (_habits.isEmpty) {
      return 0;
    }
    return doneCountFor(date) / _habits.length;
  }

  bool isDone(Habit habit, [DateTime? date]) => habit.isDoneOn(date ?? today);

  void toggle(Habit habit, [DateTime? date]) {
    final day = date ?? today;
    habit.setDoneOn(day, !habit.isDoneOn(day));
    notifyListeners();
  }

  void addHabit({
    required String name,
    required String emoji,
    required Color color,
  }) {
    _habits.add(
      Habit(
        id: _nextId++,
        name: name.trim(),
        emoji: emoji,
        color: color,
      ),
    );
    notifyListeners();
  }

  void updateHabit(
    Habit habit, {
    required String name,
    required String emoji,
    required Color color,
  }) {
    habit.name = name.trim();
    habit.emoji = emoji;
    habit.color = color;
    notifyListeners();
  }

  void removeHabit(Habit habit) {
    _habits.remove(habit);
    notifyListeners();
  }

  int currentStreak(Habit habit) {
    var streak = 0;
    var day = today;
    if (!habit.isDoneOn(day)) {
      day = day.subtract(const Duration(days: 1));
    }
    while (habit.isDoneOn(day)) {
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int bestStreak(Habit habit) {
    if (habit.completedDays.isEmpty) {
      return 0;
    }
    final days = habit.completedDays.toList()..sort();
    var best = 1;
    var run = 1;
    DateTime? previous;
    for (final key in days) {
      final day = DateTime.parse(key);
      if (previous != null && day.difference(previous).inDays == 1) {
        run++;
      } else {
        run = 1;
      }
      if (run > best) {
        best = run;
      }
      previous = day;
    }
    return best;
  }

  List<DayProgress> recentDays(int count) {
    final result = <DayProgress>[];
    for (var i = count - 1; i >= 0; i--) {
      final day = today.subtract(Duration(days: i));
      result.add(
        DayProgress(
          date: day,
          done: doneCountFor(day),
          total: _habits.length,
        ),
      );
    }
    return result;
  }
}
