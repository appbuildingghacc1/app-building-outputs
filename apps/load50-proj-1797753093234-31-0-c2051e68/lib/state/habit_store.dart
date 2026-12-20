import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../models/habit.dart';
import '../theme.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime? now}) {
    _seed(dateOnly(now ?? DateTime.now()));
  }

  final List<Habit> _habits = <Habit>[];
  int _idCounter = 0;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  DateTime get today => dateOnly(DateTime.now());

  bool get isEmpty => _habits.isEmpty;

  bool get allDone => _habits.isNotEmpty && doneToday == _habits.length;

  int get doneToday => completedOn(today);

  int get totalCheckIns {
    return _habits.fold<int>(
        0, (int sum, Habit habit) => sum + habit.totalCheckIns);
  }

  double get todayProgress {
    if (_habits.isEmpty) {
      return 0;
    }
    return doneToday / _habits.length;
  }

  int get bestCurrentStreak {
    if (_habits.isEmpty) {
      return 0;
    }
    return _habits
        .map((Habit habit) => habit.streakFor(today))
        .reduce(math.max);
  }

  List<DateTime> get lastSevenDays {
    final DateTime end = today;
    return List<DateTime>.generate(
      7,
      (int index) => DateTime(end.year, end.month, end.day - (6 - index)),
    );
  }

  int get weekCheckIns {
    return _habits.fold<int>(
      0,
      (int sum, Habit habit) => sum + habit.completedIn(lastSevenDays),
    );
  }

  int get weekPossible => _habits.length * 7;

  double get weekProgress {
    if (weekPossible == 0) {
      return 0;
    }
    return weekCheckIns / weekPossible;
  }

  int completedOn(DateTime date) {
    return _habits.where((Habit habit) => habit.isCompletedOn(date)).length;
  }

  Habit? findHabit(String id) {
    for (final Habit habit in _habits) {
      if (habit.id == id) {
        return habit;
      }
    }
    return null;
  }

  Habit addHabit({
    required String name,
    required String emoji,
    required int colorValue,
  }) {
    final Habit habit = Habit(
      id: _newId(),
      name: name.trim(),
      emoji: emoji,
      colorValue: colorValue,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void updateHabit(
    String id, {
    required String name,
    required String emoji,
    required int colorValue,
  }) {
    final Habit? habit = findHabit(id);
    if (habit == null) {
      return;
    }
    habit
      ..name = name.trim()
      ..emoji = emoji
      ..colorValue = colorValue;
    notifyListeners();
  }

  void deleteHabit(String id) {
    final int before = _habits.length;
    _habits.removeWhere((Habit habit) => habit.id == id);
    if (_habits.length != before) {
      notifyListeners();
    }
  }

  void toggleHabit(String id) {
    final Habit? habit = findHabit(id);
    if (habit == null) {
      return;
    }
    habit.toggle(today);
    notifyListeners();
  }

  void completeAllRemaining() {
    final DateTime now = today;
    bool changed = false;
    for (final Habit habit in _habits) {
      if (!habit.isCompletedOn(now)) {
        habit.setCompleted(now, true);
        changed = true;
      }
    }
    if (changed) {
      notifyListeners();
    }
  }

  String _newId() {
    _idCounter += 1;
    return 'habit_${DateTime.now().microsecondsSinceEpoch}_$_idCounter';
  }

  void _seed(DateTime base) {
    _habits.addAll(<Habit>[
      Habit(
        id: 'seed_stretch',
        name: 'Morning stretch',
        emoji: '🧘',
        colorValue: habitPalette[0],
        completedDates: _recentKeys(base, <int>[0, 1, 2, 3, 4, 5, 6]),
      ),
      Habit(
        id: 'seed_water',
        name: 'Drink more water',
        emoji: '💧',
        colorValue: habitPalette[1],
        completedDates: _recentKeys(base, <int>[0, 1, 2, 3, 4, 5, 6, 7, 8]),
      ),
      Habit(
        id: 'seed_read',
        name: 'Read 10 pages',
        emoji: '📖',
        colorValue: habitPalette[2],
        completedDates: _recentKeys(base, <int>[1, 2, 3, 4, 6]),
      ),
      Habit(
        id: 'seed_screens',
        name: 'No screens after 10',
        emoji: '🌙',
        colorValue: habitPalette[3],
        completedDates: _recentKeys(base, <int>[1, 2, 3, 5]),
      ),
    ]);
  }

  Set<String> _recentKeys(DateTime base, List<int> offsets) {
    return offsets
        .map((int offset) => DateTime(base.year, base.month, base.day - offset))
        .map(dayKey)
        .toSet();
  }
}
