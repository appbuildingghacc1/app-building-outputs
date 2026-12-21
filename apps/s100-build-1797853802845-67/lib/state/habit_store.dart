import 'package:flutter/foundation.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({
    List<Habit>? habits,
    Map<String, Set<String>>? completions,
  })  : _habits = List<Habit>.of(habits ?? const <Habit>[]),
        _completions = <String, Set<String>>{
          for (final entry
              in (completions ?? const <String, Set<String>>{}).entries)
            entry.key: <String>{...entry.value},
        };

  factory HabitStore.seeded() {
    final now = DateTime.now();
    final today = dateOnly(now);
    final yesterday = today.subtract(const Duration(days: 1));
    final habits = <Habit>[
      Habit(
        id: 'seed-water',
        name: 'Drink water',
        emoji: '💧',
        colorValue: 0xFF3B8074,
        createdAt: now,
      ),
      Habit(
        id: 'seed-walk',
        name: 'Walk for 20 minutes',
        emoji: '🚶',
        colorValue: 0xFFB06A2D,
        createdAt: now,
      ),
      Habit(
        id: 'seed-read',
        name: 'Read 10 pages',
        emoji: '📖',
        colorValue: 0xFF5B6ABF,
        createdAt: now,
      ),
    ];

    return HabitStore(
      habits: habits,
      completions: <String, Set<String>>{
        keyFor(yesterday): <String>{'seed-water', 'seed-read'},
        keyFor(today): <String>{'seed-water'},
      },
    );
  }

  final List<Habit> _habits;
  final Map<String, Set<String>> _completions;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  int get totalCompletions {
    var total = 0;
    for (final day in _completions.values) {
      total += day.length;
    }
    return total;
  }

  static DateTime dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  static String keyFor(DateTime date) {
    final day = dateOnly(date);
    final month = day.month.toString().padLeft(2, '0');
    final dayNumber = day.day.toString().padLeft(2, '0');
    return '${day.year}-$month-$dayNumber';
  }

  bool isCompleted(String habitId, [DateTime? date]) {
    final day = _completions[keyFor(date ?? DateTime.now())];
    return day?.contains(habitId) ?? false;
  }

  int completedCountOn(DateTime date) {
    return _completions[keyFor(date)]?.length ?? 0;
  }

  double completionRatioOn(DateTime date) {
    if (_habits.isEmpty) {
      return 0;
    }
    return completedCountOn(date) / _habits.length;
  }

  int streakFor(String habitId, {DateTime? today}) {
    var day = dateOnly(today ?? DateTime.now());
    if (!isCompleted(habitId, day)) {
      day = day.subtract(const Duration(days: 1));
    }

    var streak = 0;
    while (isCompleted(habitId, day)) {
      streak += 1;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }

  double weekRateFor(String habitId, {DateTime? today}) {
    final days = lastDays(7, today: today);
    final completed = days.where((day) => isCompleted(habitId, day)).length;
    return completed / days.length;
  }

  double weeklyCompletionRate({DateTime? today}) {
    if (_habits.isEmpty) {
      return 0;
    }
    final days = lastDays(7, today: today);
    final completed = days.fold<int>(
      0,
      (total, day) => total + completedCountOn(day),
    );
    return completed / (_habits.length * days.length);
  }

  List<DateTime> lastDays(int count, {DateTime? today}) {
    final end = dateOnly(today ?? DateTime.now());
    return List<DateTime>.generate(
      count,
      (index) => end.subtract(Duration(days: count - 1 - index)),
      growable: false,
    );
  }

  void toggleCompletion(String habitId, [DateTime? date]) {
    if (!_habits.any((habit) => habit.id == habitId)) {
      return;
    }

    final key = keyFor(date ?? DateTime.now());
    final completed = _completions.putIfAbsent(key, () => <String>{});
    if (!completed.add(habitId)) {
      completed.remove(habitId);
    }
    if (completed.isEmpty) {
      _completions.remove(key);
    }
    notifyListeners();
  }

  void addHabit({
    required String name,
    required String emoji,
    required int colorValue,
  }) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }

    _habits.add(
      Habit(
        id: 'habit-${DateTime.now().microsecondsSinceEpoch}',
        name: trimmed,
        emoji: emoji,
        colorValue: colorValue,
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void updateHabit(
    String habitId, {
    required String name,
    required String emoji,
    required int colorValue,
  }) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }

    final index = _habits.indexWhere((habit) => habit.id == habitId);
    if (index == -1) {
      return;
    }
    _habits[index] = _habits[index].copyWith(
      name: trimmed,
      emoji: emoji,
      colorValue: colorValue,
    );
    notifyListeners();
  }

  void deleteHabit(String habitId) {
    _habits.removeWhere((habit) => habit.id == habitId);
    for (final completed in _completions.values) {
      completed.remove(habitId);
    }
    _completions.removeWhere((key, value) => value.isEmpty);
    notifyListeners();
  }
}
