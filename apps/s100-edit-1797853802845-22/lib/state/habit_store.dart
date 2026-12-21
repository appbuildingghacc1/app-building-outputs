import 'package:flutter/foundation.dart';

import '../models/habit.dart';
import '../utils/dates.dart';

class HabitStore extends ChangeNotifier {
  HabitStore() {
    _habits.addAll(_seedHabits);
    _seedHistory();
  }

  static const List<Habit> _seedHabits = <Habit>[
    Habit(
      id: 'habit-water',
      name: 'Drink water',
      emoji: '💧',
      colorValue: 0xFF2F6B5F,
    ),
    Habit(
      id: 'habit-walk',
      name: 'Morning walk',
      emoji: '🚶',
      colorValue: 0xFFB26A00,
    ),
    Habit(
      id: 'habit-read',
      name: 'Read 10 pages',
      emoji: '📖',
      colorValue: 0xFF4A5BA8,
    ),
    Habit(
      id: 'habit-meditate',
      name: 'Meditate',
      emoji: '🧘',
      colorValue: 0xFFB05A78,
    ),
  ];

  final List<Habit> _habits = <Habit>[];
  final Map<String, Set<String>> _completions = <String, Set<String>>{};
  int _nextId = 0;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  bool isDone(Habit habit, [DateTime? day]) {
    final Set<String>? done = _completions[dayKey(day ?? DateTime.now())];
    return done != null && done.contains(habit.id);
  }

  int doneCount(DateTime day) {
    final Set<String>? done = _completions[dayKey(day)];
    if (done == null || done.isEmpty) {
      return 0;
    }
    return _habits.where((Habit habit) => done.contains(habit.id)).length;
  }

  double completion(DateTime day) {
    if (_habits.isEmpty) {
      return 0;
    }
    return doneCount(day) / _habits.length;
  }

  void toggle(Habit habit, DateTime day) {
    final Set<String> done = _completions.putIfAbsent(
      dayKey(day),
      () => <String>{},
    );
    if (!done.remove(habit.id)) {
      done.add(habit.id);
    }
    notifyListeners();
  }

  void addHabit({
    required String name,
    required String emoji,
    required int colorValue,
  }) {
    _habits.add(
      Habit(
        id: 'habit-${DateTime.now().microsecondsSinceEpoch}-${_nextId++}',
        name: name,
        emoji: emoji,
        colorValue: colorValue,
      ),
    );
    notifyListeners();
  }

  void removeHabit(Habit habit) {
    _habits.removeWhere((Habit item) => item.id == habit.id);
    for (final Set<String> done in _completions.values) {
      done.remove(habit.id);
    }
    notifyListeners();
  }

  int currentStreak(Habit habit, {DateTime? now}) {
    DateTime cursor = dateOnly(now ?? DateTime.now());
    if (!isDone(habit, cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    int streak = 0;
    while (isDone(habit, cursor)) {
      streak += 1;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int bestStreak(Habit habit, {DateTime? now}) {
    final DateTime today = dateOnly(now ?? DateTime.now());
    int streak = 0;
    int best = 0;
    for (int offset = 89; offset >= 0; offset -= 1) {
      final DateTime day = today.subtract(Duration(days: offset));
      if (isDone(habit, day)) {
        streak += 1;
        if (streak > best) {
          best = streak;
        }
      } else {
        streak = 0;
      }
    }
    return best;
  }

  int perfectDayStreak({DateTime? now}) {
    if (_habits.isEmpty) {
      return 0;
    }
    bool perfect(DateTime day) =>
        _habits.every((Habit habit) => isDone(habit, day));

    DateTime cursor = dateOnly(now ?? DateTime.now());
    if (!perfect(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    int streak = 0;
    while (perfect(cursor)) {
      streak += 1;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  List<DateTime> recentDays(int count, {DateTime? now}) {
    final DateTime today = dateOnly(now ?? DateTime.now());
    return List<DateTime>.generate(
      count,
      (int index) => today.subtract(Duration(days: count - 1 - index)),
    );
  }

  int weekCheckIns({DateTime? now}) => recentDays(7, now: now).fold<int>(
        0,
        (int total, DateTime day) => total + doneCount(day),
      );

  void _seedHistory() {
    final DateTime today = dateOnly(DateTime.now());
    for (int offset = 1; offset <= 24; offset += 1) {
      final DateTime day = today.subtract(Duration(days: offset));
      for (int index = 0; index < _habits.length; index += 1) {
        final Habit habit = _habits[index];
        final int signal =
            (day.year + day.month * 3 + day.day * 7 + index * 11) % 10;
        final int threshold = index == 2 ? 4 : 3;
        if (signal >= threshold) {
          _completions
              .putIfAbsent(dayKey(day), () => <String>{})
              .add(habit.id);
        }
      }
    }
  }
}
