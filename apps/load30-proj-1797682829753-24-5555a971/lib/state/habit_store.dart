import 'package:flutter/foundation.dart';

import '../models/habit.dart';
import '../utils/date_labels.dart';

class DaySummary {
  const DaySummary({
    required this.date,
    required this.completed,
    required this.total,
  });

  final DateTime date;
  final int completed;
  final int total;

  double get fraction => total == 0 ? 0 : completed / total;
}

class HabitStore extends ChangeNotifier {
  HabitStore();

  final List<Habit> _habits = <Habit>[];
  final Map<String, Set<String>> _completions = <String, Set<String>>{};
  int _nextId = 100;

  factory HabitStore.seeded() {
    final store = HabitStore();
    final today = dateOnly(DateTime.now());

    store._habits.addAll(const <Habit>[
      Habit(id: 'h1', name: 'Morning walk', emoji: '🚶', colorIndex: 0),
      Habit(id: 'h2', name: 'Read ten pages', emoji: '📖', colorIndex: 1),
      Habit(id: 'h3', name: 'Drink more water', emoji: '💧', colorIndex: 2),
      Habit(id: 'h4', name: 'Evening stretch', emoji: '🧘', colorIndex: 3),
    ]);

    const Map<String, List<int>> history = <String, List<int>>{
      'h1': <int>[1, 2, 3, 5, 6],
      'h2': <int>[1, 2, 4, 6],
      'h3': <int>[0, 1, 2, 3, 5, 6],
      'h4': <int>[2, 5],
    };

    history.forEach((String habitId, List<int> daysAgo) {
      final Set<String> done = store._completions.putIfAbsent(
        habitId,
        () => <String>{},
      );
      for (final int offset in daysAgo) {
        done.add(dayKey(today.subtract(Duration(days: offset))));
      }
    });

    return store;
  }

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  bool isDone(String habitId, DateTime date) {
    return _completions[habitId]?.contains(dayKey(date)) ?? false;
  }

  void toggleDone(String habitId, DateTime date) {
    final Set<String> done = _completions.putIfAbsent(
      habitId,
      () => <String>{},
    );
    final String key = dayKey(date);
    if (!done.add(key)) {
      done.remove(key);
    }
    notifyListeners();
  }

  int completedOn(DateTime date) {
    var count = 0;
    for (final Habit habit in _habits) {
      if (isDone(habit.id, date)) count++;
    }
    return count;
  }

  int weeklyCount(Habit habit, DateTime today) {
    final DateTime day = dateOnly(today);
    var count = 0;
    for (var offset = 0; offset < 7; offset++) {
      if (isDone(habit.id, day.subtract(Duration(days: offset)))) count++;
    }
    return count;
  }

  int streakFor(Habit habit, DateTime today) {
    DateTime day = dateOnly(today);
    if (!isDone(habit.id, day)) {
      day = day.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (isDone(habit.id, day)) {
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int bestStreak(DateTime today) {
    var best = 0;
    for (final Habit habit in _habits) {
      final int streak = streakFor(habit, today);
      if (streak > best) best = streak;
    }
    return best;
  }

  int get totalCheckIns {
    return _completions.values.fold<int>(
      0,
      (int total, Set<String> days) => total + days.length,
    );
  }

  List<DaySummary> lastSevenDays(DateTime today) {
    final DateTime day = dateOnly(today);
    return List<DaySummary>.generate(7, (int index) {
      final DateTime date = day.subtract(Duration(days: 6 - index));
      return DaySummary(
        date: date,
        completed: completedOn(date),
        total: _habits.length,
      );
    });
  }

  void addHabit({required String name, required String emoji, required int colorIndex}) {
    _habits.add(
      Habit(
        id: 'h${_nextId++}',
        name: name.trim(),
        emoji: emoji,
        colorIndex: colorIndex,
      ),
    );
    notifyListeners();
  }

  void updateHabit(
    String id, {
    required String name,
    required String emoji,
    required int colorIndex,
  }) {
    final int index = _habits.indexWhere((Habit habit) => habit.id == id);
    if (index == -1) return;
    _habits[index] = _habits[index].copyWith(
      name: name.trim(),
      emoji: emoji,
      colorIndex: colorIndex,
    );
    notifyListeners();
  }

  void removeHabit(String id) {
    _habits.removeWhere((Habit habit) => habit.id == id);
    _completions.remove(id);
    notifyListeners();
  }
}
