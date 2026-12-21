import 'package:flutter/material.dart';

import '../models/habit.dart';

/// In-memory source of truth for habits, completions and derived stats.
class HabitStore extends ChangeNotifier {
  HabitStore({DateTime Function()? clock}) : _clock = clock ?? DateTime.now {
    _seed();
  }

  final DateTime Function() _clock;
  final List<Habit> _habits = <Habit>[];

  List<Habit> get habits => List.unmodifiable(_habits);

  DateTime get today => Habit.dayKey(_clock());

  bool get isEmpty => _habits.isEmpty;

  int get doneToday => _habits.where((habit) => habit.isDone(today)).length;

  int get totalToday => _habits.length;

  double get todayProgress =>
      _habits.isEmpty ? 0 : doneToday / _habits.length;

  int get bestStreak {
    var best = 0;
    for (final habit in _habits) {
      final streak = habit.streakOn(today);
      if (streak > best) best = streak;
    }
    return best;
  }

  /// The last seven days, oldest first, ending today.
  List<DateTime> get lastSevenDays =>
      List<DateTime>.generate(7, (index) => Habit.shift(today, index - 6));

  int completedOn(DateTime day) =>
      _habits.where((habit) => habit.isDone(day)).length;

  double completionOn(DateTime day) =>
      _habits.isEmpty ? 0 : completedOn(day) / _habits.length;

  int get checkInsThisWeek {
    var total = 0;
    for (final day in lastSevenDays) {
      total += completedOn(day);
    }
    return total;
  }

  void toggleToday(Habit habit) {
    habit.setDone(today, !habit.isDone(today));
    notifyListeners();
  }

  void toggleOn(Habit habit, DateTime day) {
    habit.setDone(day, !habit.isDone(day));
    notifyListeners();
  }

  void addHabit({
    required String name,
    required String emoji,
    required Color color,
  }) {
    final id = 'habit-${DateTime.now().microsecondsSinceEpoch}-${_habits.length}';
    _habits.add(
      Habit(
        id: id,
        name: name.trim(),
        emoji: emoji,
        color: color,
        createdAt: today,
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
    habit
      ..name = name.trim()
      ..emoji = emoji
      ..color = color;
    notifyListeners();
  }

  void removeHabit(Habit habit) {
    _habits.remove(habit);
    notifyListeners();
  }

  void _seed() {
    final start = today;
    final water = Habit(
      id: 'habit-water',
      name: 'Drink water',
      emoji: '💧',
      color: const Color(0xFF00639B),
      createdAt: Habit.shift(start, -12),
    );
    for (var i = 0; i < 5; i++) {
      water.setDone(Habit.shift(start, -i), true);
    }

    final move = Habit(
      id: 'habit-move',
      name: 'Move for 10 minutes',
      emoji: '🚶',
      color: const Color(0xFF386A20),
      createdAt: Habit.shift(start, -9),
    );
    for (var i = 1; i < 4; i++) {
      move.setDone(Habit.shift(start, -i), true);
    }

    final read = Habit(
      id: 'habit-read',
      name: 'Read 10 pages',
      emoji: '📖',
      color: const Color(0xFF6750A4),
      createdAt: Habit.shift(start, -7),
    );
    for (var i = 0; i < 3; i++) {
      read.setDone(Habit.shift(start, -i), true);
    }

    final windDown = Habit(
      id: 'habit-wind-down',
      name: 'No screens before bed',
      emoji: '🌙',
      color: const Color(0xFF8C4A60),
      createdAt: Habit.shift(start, -4),
    );
    windDown.setDone(Habit.shift(start, -2), true);

    _habits.addAll(<Habit>[water, move, read, windDown]);
  }
}
