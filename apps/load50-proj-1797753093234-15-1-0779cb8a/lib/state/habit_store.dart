import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/habit.dart';
import '../utils/date_utils.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime? today}) : today = dateOnly(today ?? DateTime.now()) {
    _seed();
  }

  final DateTime today;
  final List<Habit> _habits = [];
  int _nextId = 1;

  List<Habit> get habits => List.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  int get totalCheckIns =>
      _habits.fold(0, (sum, habit) => sum + habit.completedOn.length);

  int get bestStreakOverall => _habits.fold(
        0,
        (best, habit) => max(best, bestStreak(habit)),
      );

  Habit? habitById(String id) {
    for (final habit in _habits) {
      if (habit.id == id) return habit;
    }
    return null;
  }

  int doneCount(DateTime day) =>
      _habits.where((habit) => habit.isDone(day)).length;

  double completionRatio(DateTime day) {
    if (_habits.isEmpty) return 0;
    return doneCount(day) / _habits.length;
  }

  bool get isTodayComplete =>
      _habits.isNotEmpty && doneCount(today) == _habits.length;

  List<DayProgress> lastDays(int count) {
    final days = <DayProgress>[];
    for (var offset = count - 1; offset >= 0; offset--) {
      final day = addDays(today, -offset);
      days.add(
        DayProgress(
          date: day,
          done: doneCount(day),
          total: _habits.length,
        ),
      );
    }
    return days;
  }

  int currentStreak(Habit habit, {DateTime? on}) {
    var cursor = dateOnly(on ?? today);
    if (!habit.isDone(cursor)) {
      cursor = addDays(cursor, -1);
    }
    var streak = 0;
    while (habit.isDone(cursor) && streak < 3650) {
      streak++;
      cursor = addDays(cursor, -1);
    }
    return streak;
  }

  int bestStreak(Habit habit) {
    if (habit.completedOn.isEmpty) return 0;
    final days = habit.completedOn.map(DateTime.parse).toList()..sort();
    var best = 1;
    var run = 1;
    for (var i = 1; i < days.length; i++) {
      final gap = days[i].difference(days[i - 1]).inDays;
      if (gap == 1) {
        run++;
      } else if (gap > 1) {
        run = 1;
      }
      if (run > best) best = run;
    }
    return best;
  }

  void toggleHabit(String id, DateTime day) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index < 0) return;
    final habit = _habits[index];
    final completed = {...habit.completedOn};
    final key = dateKey(day);
    if (!completed.remove(key)) {
      completed.add(key);
    }
    _habits[index] = habit.copyWith(completedOn: completed);
    notifyListeners();
  }

  void completeAll(DateTime day) {
    final key = dateKey(day);
    var changed = false;
    for (var i = 0; i < _habits.length; i++) {
      final habit = _habits[i];
      if (!habit.completedOn.contains(key)) {
        _habits[i] = habit.copyWith(
          completedOn: {...habit.completedOn, key},
        );
        changed = true;
      }
    }
    if (changed) notifyListeners();
  }

  void clearDay(DateTime day) {
    final key = dateKey(day);
    var changed = false;
    for (var i = 0; i < _habits.length; i++) {
      final habit = _habits[i];
      if (habit.completedOn.contains(key)) {
        _habits[i] = habit.copyWith(
          completedOn: {...habit.completedOn}..remove(key),
        );
        changed = true;
      }
    }
    if (changed) notifyListeners();
  }

  void addHabit({
    required String name,
    required String emoji,
    required int colorValue,
  }) {
    _habits.add(
      Habit(
        id: 'habit-${_nextId++}',
        name: name,
        emoji: emoji,
        colorValue: colorValue,
        completedOn: <String>{},
      ),
    );
    notifyListeners();
  }

  void updateHabit(
    String id, {
    required String name,
    required String emoji,
    required int colorValue,
  }) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index < 0) return;
    _habits[index] = _habits[index].copyWith(
      name: name,
      emoji: emoji,
      colorValue: colorValue,
    );
    notifyListeners();
  }

  void deleteHabit(String id) {
    final before = _habits.length;
    _habits.removeWhere((habit) => habit.id == id);
    if (_habits.length != before) notifyListeners();
  }

  void _seed() {
    Set<String> history(List<int> offsets) =>
        offsets.map((offset) => dateKey(addDays(today, -offset))).toSet();

    _habits.addAll([
      Habit(
        id: 'water',
        name: 'Drink water',
        emoji: '💧',
        colorValue: habitColorValues[0],
        completedOn: history([0, 1, 2, 3, 4, 5, 7, 8, 9, 10, 11, 12, 14]),
      ),
      Habit(
        id: 'read',
        name: 'Read 20 pages',
        emoji: '📖',
        colorValue: habitColorValues[3],
        completedOn: history([0, 1, 2, 3, 5, 6, 7, 8, 10, 11, 13]),
      ),
      Habit(
        id: 'move',
        name: 'Move your body',
        emoji: '🏃',
        colorValue: habitColorValues[1],
        completedOn: history([1, 2, 4, 5, 6, 8, 9, 11, 12, 14]),
      ),
      Habit(
        id: 'tidy',
        name: 'Tidy for 10 minutes',
        emoji: '🧹',
        colorValue: habitColorValues[2],
        completedOn: history([1, 3, 4, 6, 7, 9, 10, 12, 13, 14]),
      ),
      Habit(
        id: 'gratitude',
        name: 'Practice gratitude',
        emoji: '✍️',
        colorValue: habitColorValues[4],
        completedOn: history([1, 2, 4, 5, 6, 7, 9, 10, 11, 13, 14]),
      ),
    ]);
  }
}
