import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../models/habit.dart';

/// In-memory habit state: the habit list plus a day-by-day completion log.
class HabitStore extends ChangeNotifier {
  HabitStore({DateTime Function()? now}) : _now = now ?? DateTime.now {
    _seedSampleData();
  }

  final DateTime Function() _now;
  final List<Habit> _habits = [];
  final Map<String, Set<String>> _completions = {};
  int _nextId = 1;

  DateTime get today => dateOnly(_now());

  List<Habit> get habits => UnmodifiableListView(_habits);

  bool get isEmpty => _habits.isEmpty;

  static DateTime dateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  static String keyFor(DateTime day) {
    final d = dateOnly(day);
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final dayOfMonth = d.day.toString().padLeft(2, '0');
    return '$y-$m-$dayOfMonth';
  }

  DateTime _dayOffset(int offsetFromToday) {
    final t = today;
    return DateTime(t.year, t.month, t.day + offsetFromToday);
  }

  bool isDoneOn(String habitId, DateTime day) =>
      _completions[keyFor(day)]?.contains(habitId) ?? false;

  bool isDoneToday(String habitId) => isDoneOn(habitId, today);

  int completionCountFor(DateTime day) =>
      _habits.where((h) => isDoneOn(h.id, day)).length;

  double completionRatioFor(DateTime day) {
    if (_habits.isEmpty) return 0;
    return completionCountFor(day) / _habits.length;
  }

  int get completedToday => completionCountFor(today);

  int get totalToday => _habits.length;

  bool get allDoneToday =>
      _habits.isNotEmpty && completedToday == _habits.length;

  void toggle(String habitId, {DateTime? day}) {
    if (!_habits.any((h) => h.id == habitId)) return;
    final key = keyFor(day ?? today);
    final done = _completions.putIfAbsent(key, () => <String>{});
    if (!done.remove(habitId)) {
      done.add(habitId);
    }
    if (done.isEmpty) {
      _completions.remove(key);
    }
    notifyListeners();
  }

  void markAllDoneToday() {
    final done = _completions.putIfAbsent(keyFor(today), () => <String>{});
    var changed = false;
    for (final habit in _habits) {
      if (done.add(habit.id)) changed = true;
    }
    if (changed) notifyListeners();
  }

  /// Consecutive completed days ending today, or ending yesterday when the
  /// habit has not been checked off yet today.
  int currentStreak(String habitId) {
    var offset = 0;
    if (!isDoneOn(habitId, today)) {
      offset = -1;
      if (!isDoneOn(habitId, _dayOffset(-1))) return 0;
    }
    var streak = 0;
    while (isDoneOn(habitId, _dayOffset(offset))) {
      streak++;
      offset--;
    }
    return streak;
  }

  int bestStreak(String habitId) {
    final days = <DateTime>[];
    _completions.forEach((key, ids) {
      if (ids.contains(habitId)) {
        days.add(DateTime.parse(key));
      }
    });
    if (days.isEmpty) return 0;
    days.sort();
    var best = 1;
    var run = 1;
    for (var i = 1; i < days.length; i++) {
      final prev = DateTime.utc(days[i - 1].year, days[i - 1].month, days[i - 1].day);
      final cur = DateTime.utc(days[i].year, days[i].month, days[i].day);
      if (cur.difference(prev).inDays == 1) {
        run++;
        if (run > best) best = run;
      } else {
        run = 1;
      }
    }
    return best;
  }

  int bestStreakOverall() {
    var best = 0;
    for (final habit in _habits) {
      final streak = bestStreak(habit.id);
      if (streak > best) best = streak;
    }
    return best;
  }

  /// Completed days for [habitId] over the last [days] days, today included.
  int completionsInLastDays(String habitId, {int days = 7}) {
    var count = 0;
    for (var i = 0; i < days; i++) {
      if (isDoneOn(habitId, _dayOffset(-i))) count++;
    }
    return count;
  }

  int totalCompletionsInLastDays(int days) {
    var count = 0;
    for (var i = 0; i < days; i++) {
      count += completionCountFor(_dayOffset(-i));
    }
    return count;
  }

  DateTime dayAt(int daysAgo) => _dayOffset(-daysAgo);

  Habit addHabit({
    required String name,
    required String emoji,
    required int colorValue,
  }) {
    final habit = Habit(
      id: 'habit-${_nextId++}',
      name: name.trim(),
      emoji: emoji,
      colorValue: colorValue,
      createdAt: today,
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
    final index = _habits.indexWhere((h) => h.id == id);
    if (index == -1) return;
    _habits[index] = _habits[index].copyWith(
      name: name.trim(),
      emoji: emoji,
      colorValue: colorValue,
    );
    notifyListeners();
  }

  void deleteHabit(String id) {
    final removed = _habits.length;
    _habits.removeWhere((h) => h.id == id);
    if (_habits.length == removed) return;
    final emptyKeys = <String>[];
    _completions.forEach((key, ids) {
      ids.remove(id);
      if (ids.isEmpty) emptyKeys.add(key);
    });
    for (final key in emptyKeys) {
      _completions.remove(key);
    }
    notifyListeners();
  }

  void _seedSampleData() {
    final samples = <({String name, String emoji, int color, List<int> daysAgo})>[
      (
        name: 'Drink water',
        emoji: '💧',
        color: 0xFF0D9488,
        daysAgo: [6, 5, 4, 3, 2, 1, 0],
      ),
      (
        name: 'Move your body',
        emoji: '🏃',
        color: 0xFFE11D48,
        daysAgo: [5, 4, 3, 2, 1],
      ),
      (
        name: 'Read 10 pages',
        emoji: '📖',
        color: 0xFFD97706,
        daysAgo: [3, 2, 1, 0],
      ),
      (
        name: 'Meditate',
        emoji: '🧘',
        color: 0xFF7C3AED,
        daysAgo: [4, 1],
      ),
    ];

    for (final sample in samples) {
      final habit = Habit(
        id: 'habit-${_nextId++}',
        name: sample.name,
        emoji: sample.emoji,
        colorValue: sample.color,
        createdAt: _dayOffset(-6),
      );
      _habits.add(habit);
      for (final daysAgo in sample.daysAgo) {
        _completions
            .putIfAbsent(keyFor(_dayOffset(-daysAgo)), () => <String>{})
            .add(habit.id);
      }
    }
  }
}
