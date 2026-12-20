import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({
    List<Habit>? habits,
    ThemeMode themeMode = ThemeMode.system,
  })  : _habits = habits ?? starterHabits(),
        _themeMode = themeMode;

  final List<Habit> _habits;
  ThemeMode _themeMode;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);
  ThemeMode get themeMode => _themeMode;
  int get totalHabits => _habits.length;

  static List<Habit> starterHabits() {
    final DateTime now = DateTime.now();

    Set<String> daysAgo(List<int> offsets) => offsets
        .map((int offset) => dayKey(now.subtract(Duration(days: offset))))
        .toSet();

    return <Habit>[
      Habit(
        id: 'starter-water',
        name: 'Drink a glass of water',
        icon: Icons.water_drop,
        completions: daysAgo(<int>[0, 1, 2, 3]),
      ),
      Habit(
        id: 'starter-read',
        name: 'Read for 10 minutes',
        icon: Icons.menu_book,
        completions: daysAgo(<int>[0, 1, 3]),
      ),
      Habit(
        id: 'starter-move',
        name: 'Move for 20 minutes',
        icon: Icons.directions_walk,
        completions: daysAgo(<int>[1, 2]),
      ),
      Habit(
        id: 'starter-calm',
        name: 'Take a calm minute',
        icon: Icons.self_improvement,
        completions: daysAgo(<int>[0]),
      ),
    ];
  }

  Habit? habitById(String id) {
    for (final Habit habit in _habits) {
      if (habit.id == id) {
        return habit;
      }
    }
    return null;
  }

  bool isDone(Habit habit, DateTime day) => habit.isDoneOn(day);

  void toggleHabit(Habit habit, DateTime day) {
    final String key = dayKey(day);
    if (!habit.completions.remove(key)) {
      habit.completions.add(key);
    }
    notifyListeners();
  }

  void toggleToday(Habit habit) => toggleHabit(habit, DateTime.now());

  void addHabit(String name, IconData icon) {
    final String trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    _habits.add(Habit(
      id: 'habit-${DateTime.now().microsecondsSinceEpoch}',
      name: trimmed,
      icon: icon,
    ));
    notifyListeners();
  }

  void removeHabit(String id) {
    final int before = _habits.length;
    _habits.removeWhere((Habit habit) => habit.id == id);
    if (_habits.length != before) {
      notifyListeners();
    }
  }

  int completedOn(DateTime day) =>
      _habits.where((Habit habit) => habit.isDoneOn(day)).length;

  double rateOn(DateTime day) {
    if (_habits.isEmpty) {
      return 0;
    }
    return completedOn(day) / _habits.length;
  }

  int get completedToday => completedOn(DateTime.now());

  double get todayRate => rateOn(DateTime.now());

  List<DateTime> get lastSevenDays {
    final DateTime today = dateOnly(DateTime.now());
    return List<DateTime>.generate(
      7,
      (int index) => today.subtract(Duration(days: 6 - index)),
    );
  }

  List<int> get lastSevenDayCounts =>
      lastSevenDays.map((DateTime day) => completedOn(day)).toList();

  int get completionsThisWeek =>
      lastSevenDayCounts.fold(0, (int sum, int count) => sum + count);

  int get totalCompletions => _habits.fold(
        0,
        (int sum, Habit habit) => sum + habit.completions.length,
      );

  int get bestStreak {
    if (_habits.isEmpty) {
      return 0;
    }
    return _habits
        .map((Habit habit) => habit.streak())
        .reduce((int a, int b) => math.max(a, b));
  }

  int get activeDayStreak {
    DateTime cursor = dateOnly(DateTime.now());
    if (completedOn(cursor) == 0) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    int streak = 0;
    while (completedOn(cursor) > 0) {
      streak += 1;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) {
      return;
    }
    _themeMode = mode;
    notifyListeners();
  }

  void clearToday() {
    final String key = dayKey(DateTime.now());
    for (final Habit habit in _habits) {
      habit.completions.remove(key);
    }
    notifyListeners();
  }

  void clearHistory() {
    for (final Habit habit in _habits) {
      habit.completions.clear();
    }
    notifyListeners();
  }

  void restoreStarterHabits() {
    _habits
      ..clear()
      ..addAll(starterHabits());
    notifyListeners();
  }
}
