import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({List<Habit>? habits}) {
    if (habits == null) {
      _habits.addAll(_seedHabits());
    } else {
      _habits.addAll(habits);
    }
  }

  final List<Habit> _habits = <Habit>[];
  int _nextId = 1;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  int get totalCheckIns =>
      _habits.fold<int>(0, (int sum, Habit h) => sum + h.completions.length);

  int get bestStreak => _habits.fold<int>(
        0,
        (int best, Habit h) => math.max(best, h.streakOn(DateTime.now())),
      );

  int doneOn(DateTime day) =>
      _habits.where((Habit h) => h.isDoneOn(day)).length;

  double progressOn(DateTime day) =>
      _habits.isEmpty ? 0 : doneOn(day) / _habits.length;

  Habit? byId(String id) {
    for (final Habit habit in _habits) {
      if (habit.id == id) {
        return habit;
      }
    }
    return null;
  }

  void toggle(String habitId, DateTime day) {
    final Habit? habit = byId(habitId);
    if (habit == null) {
      return;
    }
    habit.toggle(day);
    notifyListeners();
  }

  Habit addHabit({
    required String name,
    required String emoji,
    required Color color,
  }) {
    final Habit habit = Habit(
      id: 'habit-${_nextId++}',
      name: name,
      emoji: emoji,
      color: color,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void remove(Habit habit) {
    if (_habits.remove(habit)) {
      notifyListeners();
    }
  }

  void insert(int index, Habit habit) {
    final int safeIndex = index.clamp(0, _habits.length);
    _habits.insert(safeIndex, habit);
    notifyListeners();
  }

  List<Habit> _seedHabits() {
    final DateTime today = dayKey(DateTime.now());
    Set<DateTime> daysAgo(Iterable<int> offsets) => <DateTime>{
          for (final int offset in offsets) addDays(today, -offset),
        };

    return <Habit>[
      Habit(
        id: 'habit-seed-water',
        name: 'Drink water',
        emoji: '💧',
        color: habitPalette[1],
        completions: daysAgo(<int>[1, 2, 3, 4, 5]),
      ),
      Habit(
        id: 'habit-seed-move',
        name: 'Move for 20 minutes',
        emoji: '🏃',
        color: habitPalette[2],
        completions: daysAgo(<int>[1, 3, 5]),
      ),
      Habit(
        id: 'habit-seed-read',
        name: 'Read 10 pages',
        emoji: '📖',
        color: habitPalette[3],
        completions: daysAgo(<int>[0, 2, 3, 4]),
      ),
      Habit(
        id: 'habit-seed-plan',
        name: 'Plan tomorrow',
        emoji: '🎯',
        color: habitPalette[0],
      ),
    ];
  }
}
