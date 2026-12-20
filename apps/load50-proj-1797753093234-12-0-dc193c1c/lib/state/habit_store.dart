import 'package:flutter/foundation.dart';

import '../date_helpers.dart';
import '../models/habit.dart';

@immutable
class DaySummary {
  const DaySummary({
    required this.date,
    required this.completed,
    required this.expected,
  });

  final DateTime date;
  final int completed;
  final int expected;

  bool get isPerfect => expected > 0 && completed == expected;

  double get ratio {
    if (expected == 0) return 0;
    return (completed / expected).clamp(0.0, 1.0);
  }
}

@immutable
class HabitConsistency {
  const HabitConsistency({required this.completed, required this.expected});

  final int completed;
  final int expected;

  double get ratio {
    if (expected == 0) return 0;
    return (completed / expected).clamp(0.0, 1.0);
  }
}

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime Function()? clock, bool seed = true})
      : _clock = clock ?? DateTime.now {
    if (seed) {
      _seed();
    }
  }

  final DateTime Function() _clock;
  final List<Habit> _habits = <Habit>[];
  final Map<String, Set<String>> _completions = <String, Set<String>>{};
  int _nextId = 1;

  DateTime get today => dateOnly(_clock());

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  List<Habit> habitsForPart(DayPart part) {
    return _habits.where((habit) => habit.part == part).toList(growable: false);
  }

  List<Habit> habitsOn(DateTime day) {
    final date = dateOnly(day);
    return _habits
        .where((habit) => !dateOnly(habit.createdAt).isAfter(date))
        .toList(growable: false);
  }

  bool isDone(String habitId, [DateTime? day]) {
    final date = dateOnly(day ?? today);
    return _completions[dayKey(date)]?.contains(habitId) ?? false;
  }

  void toggle(String habitId, {DateTime? day}) {
    if (!_habits.any((habit) => habit.id == habitId)) return;
    final date = dateOnly(day ?? today);
    final key = dayKey(date);
    final entries = _completions.putIfAbsent(key, () => <String>{});
    if (!entries.remove(habitId)) {
      entries.add(habitId);
    }
    if (entries.isEmpty) {
      _completions.remove(key);
    }
    notifyListeners();
  }

  Habit addHabit({
    required String name,
    required String emoji,
    required int colorIndex,
    required DayPart part,
  }) {
    final habit = Habit(
      id: 'habit_${_nextId++}',
      name: name.trim(),
      emoji: emoji,
      colorIndex: colorIndex,
      part: part,
      createdAt: today,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void updateHabit(Habit updated) {
    final index = _habits.indexWhere((habit) => habit.id == updated.id);
    if (index == -1) return;
    _habits[index] = updated;
    notifyListeners();
  }

  void deleteHabit(String habitId) {
    final removed = _habits.length;
    _habits.removeWhere((habit) => habit.id == habitId);
    if (_habits.length == removed) return;
    for (final entries in _completions.values) {
      entries.remove(habitId);
    }
    _completions.removeWhere((_, entries) => entries.isEmpty);
    notifyListeners();
  }

  DaySummary summaryFor(DateTime day) {
    final date = dateOnly(day);
    final expected = habitsOn(date);
    final entries = _completions[dayKey(date)] ?? const <String>{};
    var completed = 0;
    for (final habit in expected) {
      if (entries.contains(habit.id)) completed++;
    }
    return DaySummary(
      date: date,
      completed: completed,
      expected: expected.length,
    );
  }

  List<DaySummary> lastDays(int count) {
    final end = today;
    return List<DaySummary>.generate(
      count,
      (index) => summaryFor(addDays(end, index - (count - 1))),
      growable: false,
    );
  }

  int get currentStreak {
    var cursor = today;
    if (!summaryFor(cursor).isPerfect) {
      cursor = addDays(cursor, -1);
    }
    var count = 0;
    while (summaryFor(cursor).isPerfect) {
      count++;
      cursor = addDays(cursor, -1);
    }
    return count;
  }

  int get bestStreak {
    if (_habits.isEmpty) return 0;
    var start = dateOnly(_habits.first.createdAt);
    for (final habit in _habits) {
      final created = dateOnly(habit.createdAt);
      if (created.isBefore(start)) start = created;
    }
    final end = today;
    var best = 0;
    var run = 0;
    var cursor = start;
    while (!cursor.isAfter(end)) {
      if (summaryFor(cursor).isPerfect) {
        run++;
        if (run > best) best = run;
      } else {
        run = 0;
      }
      cursor = addDays(cursor, 1);
    }
    return best;
  }

  HabitConsistency consistencyFor(Habit habit, {int days = 30}) {
    final end = today;
    final windowStart = addDays(end, -(days - 1));
    final created = dateOnly(habit.createdAt);
    final start = created.isAfter(windowStart) ? created : windowStart;
    var expected = 0;
    var completed = 0;
    var cursor = start;
    while (!cursor.isAfter(end)) {
      expected++;
      if (isDone(habit.id, cursor)) completed++;
      cursor = addDays(cursor, 1);
    }
    return HabitConsistency(completed: completed, expected: expected);
  }

  void _seed() {
    final start = addDays(today, -6);
    _habits.addAll(<Habit>[
      Habit(
        id: 'habit_1',
        name: 'Drink 2L of water',
        emoji: '💧',
        colorIndex: 2,
        part: DayPart.morning,
        createdAt: start,
      ),
      Habit(
        id: 'habit_2',
        name: 'Move for 20 minutes',
        emoji: '🏃',
        colorIndex: 6,
        part: DayPart.morning,
        createdAt: start,
      ),
      Habit(
        id: 'habit_3',
        name: 'Read 10 pages',
        emoji: '📖',
        colorIndex: 1,
        part: DayPart.afternoon,
        createdAt: start,
      ),
      Habit(
        id: 'habit_4',
        name: 'Eat a real lunch',
        emoji: '🥗',
        colorIndex: 3,
        part: DayPart.afternoon,
        createdAt: start,
      ),
      Habit(
        id: 'habit_5',
        name: 'Tidy for 10 minutes',
        emoji: '🧹',
        colorIndex: 4,
        part: DayPart.evening,
        createdAt: start,
      ),
      Habit(
        id: 'habit_6',
        name: 'Plan tomorrow',
        emoji: '🗒️',
        colorIndex: 5,
        part: DayPart.evening,
        createdAt: start,
      ),
    ]);
    _nextId = 7;

    final history = <int, List<String>>{
      -6: <String>['habit_1', 'habit_2', 'habit_3', 'habit_5'],
      -5: <String>['habit_1', 'habit_2', 'habit_3', 'habit_4', 'habit_5'],
      -4: <String>[
        'habit_1',
        'habit_2',
        'habit_3',
        'habit_4',
        'habit_5',
        'habit_6',
      ],
      -3: <String>['habit_1', 'habit_2', 'habit_3', 'habit_4', 'habit_6'],
      -2: <String>[
        'habit_1',
        'habit_2',
        'habit_3',
        'habit_4',
        'habit_5',
        'habit_6',
      ],
      -1: <String>[
        'habit_1',
        'habit_2',
        'habit_3',
        'habit_4',
        'habit_5',
        'habit_6',
      ],
    };
    history.forEach((offset, ids) {
      _completions[dayKey(addDays(today, offset))] = ids.toSet();
    });
  }
}
