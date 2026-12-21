import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({List<Habit>? initial})
      : _habits = List<Habit>.of(initial ?? _starterHabits());

  final List<Habit> _habits;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  int get total => _habits.length;

  int get doneToday =>
      _habits.where((habit) => habit.isDoneOn(DateTime.now())).length;

  double get todayProgress => _habits.isEmpty ? 0 : doneToday / _habits.length;

  bool get allDoneToday => _habits.isNotEmpty && doneToday == _habits.length;

  int get bestStreak => _habits.fold(
      0, (best, habit) => habit.streak > best ? habit.streak : best);

  List<DateTime> get lastSevenDays {
    final today = DateTime.now();
    return List<DateTime>.generate(
      7,
      (index) => DateTime(today.year, today.month, today.day - (6 - index)),
    );
  }

  int completedOn(DateTime day) =>
      _habits.where((habit) => habit.isDoneOn(day)).length;

  int get completionsThisWeek {
    var count = 0;
    for (final day in lastSevenDays) {
      count += completedOn(day);
    }
    return count;
  }

  int get perfectDaysThisWeek {
    if (_habits.isEmpty) return 0;
    return lastSevenDays
        .where((day) => completedOn(day) == _habits.length)
        .length;
  }

  void toggleToday(Habit habit) {
    final key = Habit.dayKey(DateTime.now());
    final updated = Set<String>.of(habit.completions);
    if (!updated.remove(key)) {
      updated.add(key);
    }
    _replace(habit.copyWith(completions: updated));
  }

  void addHabit(Habit habit) {
    _habits.add(habit);
    notifyListeners();
  }

  void removeHabit(Habit habit) {
    _habits.removeWhere((item) => item.id == habit.id);
    notifyListeners();
  }

  void restoreHabit(Habit habit, int index) {
    _habits.insert(index.clamp(0, _habits.length), habit);
    notifyListeners();
  }

  void _replace(Habit habit) {
    final index = _habits.indexWhere((item) => item.id == habit.id);
    if (index == -1) return;
    _habits[index] = habit;
    notifyListeners();
  }

  static List<Habit> _starterHabits() {
    final today = DateTime.now();
    String key(int daysAgo) =>
        Habit.dayKey(DateTime(today.year, today.month, today.day - daysAgo));

    return <Habit>[
      Habit(
        id: 'starter-water',
        name: 'Drink water',
        emoji: '💧',
        color: const Color(0xFF0EA5A4),
        completions: <String>{key(1), key(2), key(3), key(4)},
      ),
      Habit(
        id: 'starter-read',
        name: 'Read 10 pages',
        emoji: '📚',
        color: const Color(0xFF7C6CF6),
        completions: <String>{key(1), key(2), key(4), key(5), key(6)},
      ),
      Habit(
        id: 'starter-move',
        name: 'Move for 20 minutes',
        emoji: '🏃',
        color: const Color(0xFFF59E0B),
        completions: <String>{key(2), key(3)},
      ),
      Habit(
        id: 'starter-breathe',
        name: 'Take a breathing break',
        emoji: '🌿',
        color: const Color(0xFF22A06B),
        completions: <String>{key(1), key(3), key(5)},
      ),
    ];
  }
}
