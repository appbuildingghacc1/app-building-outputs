import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({List<Habit>? habits}) : _habits = habits ?? <Habit>[];

  factory HabitStore.seeded({DateTime? anchor}) {
    final today = dateOnly(anchor ?? DateTime.now());
    final store = HabitStore();

    void seed(String name, String emoji, Color color, List<int> daysAgo) {
      store._habits.add(
        Habit(
          id: 'seed-${store._nextId++}',
          name: name,
          emoji: emoji,
          color: color,
          completedDays:
              daysAgo.map((offset) => dayKey(addDays(today, -offset))).toSet(),
        ),
      );
    }

    seed('Drink water', '💧', const Color(0xFF2D9CDB), [1, 2, 3, 5, 6]);
    seed('Read 10 pages', '📖', const Color(0xFF7B61FF), [1, 3, 4, 6]);
    seed('Walk outside', '🚶', const Color(0xFF27AE60), [2, 4, 5]);
    seed('Stretch for 5 minutes', '🧘', const Color(0xFFF2994A), [1, 2, 5, 6]);
    return store;
  }

  final List<Habit> _habits;
  int _nextId = 1;

  List<Habit> get habits => List.unmodifiable(_habits);

  DateTime get today => dateOnly(DateTime.now());

  List<DateTime> get lastSevenDays =>
      List<DateTime>.generate(7, (index) => addDays(today, index - 6));

  int get doneToday => _habits.where((habit) => habit.isDone(today)).length;

  double get todayProgress =>
      _habits.isEmpty ? 0 : doneToday / _habits.length;

  int completionsOn(DateTime day) =>
      _habits.where((habit) => habit.isDone(day)).length;

  int completionsIn(Iterable<DateTime> days) =>
      _habits.fold(0, (sum, habit) => sum + habit.completionsIn(days));

  int get bestStreak => _habits.fold(
        0,
        (best, habit) => math.max(best, habit.currentStreak(today)),
      );

  double get weeklyCompletionRate {
    if (_habits.isEmpty) {
      return 0;
    }
    return completionsIn(lastSevenDays) / (_habits.length * 7);
  }

  int indexOf(String id) => _habits.indexWhere((habit) => habit.id == id);

  Habit? habitById(String id) {
    final index = indexOf(id);
    return index < 0 ? null : _habits[index];
  }

  void toggleToday(String id) {
    final habit = habitById(id);
    if (habit == null) {
      return;
    }
    habit.toggle(today);
    notifyListeners();
  }

  void addHabit({
    required String name,
    required String emoji,
    required Color color,
  }) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    _habits.add(
      Habit(
        id: 'habit-${_nextId++}',
        name: trimmed,
        emoji: emoji,
        color: color,
      ),
    );
    notifyListeners();
  }

  void updateHabit({
    required String id,
    required String name,
    required String emoji,
    required Color color,
  }) {
    final habit = habitById(id);
    final trimmed = name.trim();
    if (habit == null || trimmed.isEmpty) {
      return;
    }
    habit
      ..name = trimmed
      ..emoji = emoji
      ..color = color;
    notifyListeners();
  }

  Habit? removeAt(int index) {
    if (index < 0 || index >= _habits.length) {
      return null;
    }
    final removed = _habits.removeAt(index);
    notifyListeners();
    return removed;
  }

  void restore(Habit habit, int index) {
    _habits.insert(index.clamp(0, _habits.length), habit);
    notifyListeners();
  }
}
