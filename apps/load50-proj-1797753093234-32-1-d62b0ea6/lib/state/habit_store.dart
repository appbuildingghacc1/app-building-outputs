import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:load_32_1/models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime? now}) {
    _seed(now ?? DateTime.now());
  }

  final List<Habit> _habits = [];
  int _nextId = 100;

  List<Habit> get habits => List.unmodifiable(_habits);

  int get habitCount => _habits.length;

  bool get isEmpty => _habits.isEmpty;

  Habit? habitById(String id) {
    for (final habit in _habits) {
      if (habit.id == id) {
        return habit;
      }
    }
    return null;
  }

  int completedToday(DateTime now) =>
      _habits.where((habit) => habit.isDone(now)).length;

  double completionFor(DateTime day) {
    if (_habits.isEmpty) {
      return 0;
    }
    final done = _habits.where((habit) => habit.isDone(day)).length;
    return done / _habits.length;
  }

  int get totalCheckIns =>
      _habits.fold(0, (sum, habit) => sum + habit.totalCheckIns);

  int bestCurrentStreak(DateTime now) => _habits.fold(
        0,
        (best, habit) => math.max(best, habit.currentStreak(now)),
      );

  int longestStreak() => _habits.fold(
        0,
        (best, habit) => math.max(best, habit.longestStreak()),
      );

  void toggleHabit(String id, {DateTime? now}) {
    final habit = habitById(id);
    if (habit == null) {
      return;
    }
    habit.toggle(now ?? DateTime.now());
    notifyListeners();
  }

  void addHabit({
    required String name,
    required String emoji,
    DateTime? now,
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
        createdAt: now ?? DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void removeHabit(String id) {
    final before = _habits.length;
    _habits.removeWhere((habit) => habit.id == id);
    if (_habits.length != before) {
      notifyListeners();
    }
  }

  void _seed(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);

    Set<String> daysAgo(Set<int> offsets) => offsets
        .map((offset) => Habit.dayKey(today.subtract(Duration(days: offset))))
        .toSet();

    _habits.addAll([
      Habit(
        id: 'habit-1',
        name: 'Drink water',
        emoji: '💧',
        createdAt: today.subtract(const Duration(days: 24)),
        completions: daysAgo({0, 1, 2, 4, 5, 7, 9, 11, 13, 15}),
      ),
      Habit(
        id: 'habit-2',
        name: 'Read 10 pages',
        emoji: '📖',
        createdAt: today.subtract(const Duration(days: 20)),
        completions: daysAgo({1, 2, 3, 5, 6, 8, 10, 12, 14}),
      ),
      Habit(
        id: 'habit-3',
        name: 'Evening walk',
        emoji: '🚶',
        createdAt: today.subtract(const Duration(days: 17)),
        completions: daysAgo({0, 2, 3, 4, 6, 7, 10, 12, 13}),
      ),
      Habit(
        id: 'habit-4',
        name: 'Meditate',
        emoji: '🧘',
        createdAt: today.subtract(const Duration(days: 14)),
        completions: daysAgo({1, 2, 4, 6, 8, 9, 11, 14}),
      ),
    ]);
  }
}

class HabitScope extends InheritedNotifier<HabitStore> {
  const HabitScope({
    super.key,
    required HabitStore store,
    required super.child,
  }) : super(notifier: store);

  static HabitStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<HabitScope>();
    assert(scope != null, 'HabitScope was not found above this widget.');
    return scope!.notifier!;
  }
}
