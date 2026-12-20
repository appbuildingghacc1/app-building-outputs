import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../utils/dates.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime? now}) {
    _today = dateOnly(now ?? DateTime.now());
    _habits.addAll(_seedHabits());
    _seedHistory();
  }

  static const List<Color> palette = <Color>[
    Color(0xFF3F6B4F),
    Color(0xFF5B5F9E),
    Color(0xFF9A5B3F),
    Color(0xFF2F6E7A),
    Color(0xFF7A4E7E),
    Color(0xFF6B6B2F),
  ];

  late final DateTime _today;
  final List<Habit> _habits = <Habit>[];
  final Map<String, Set<String>> _completions = <String, Set<String>>{};
  int _nextId = 1000;

  DateTime get today => _today;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  int get habitCount => _habits.length;

  int get totalCheckIns {
    int total = 0;
    for (final Set<String> ids in _completions.values) {
      total += ids.length;
    }
    return total;
  }

  List<Habit> _seedHabits() {
    return <Habit>[
      Habit(id: 'h1', name: 'Drink water', emoji: '💧', color: palette[3]),
      Habit(id: 'h2', name: 'Read 20 minutes', emoji: '📖', color: palette[0]),
      Habit(id: 'h3', name: 'Move your body', emoji: '🏃', color: palette[1]),
      Habit(id: 'h4', name: 'Practice gratitude', emoji: '✍️', color: palette[4]),
      Habit(id: 'h5', name: 'No screens before bed', emoji: '🌙', color: palette[2]),
    ];
  }

  void _seedHistory() {
    const Map<String, List<int>> history = <String, List<int>>{
      'h1': <int>[1, 2, 3, 5, 6],
      'h2': <int>[1, 2, 4],
      'h3': <int>[2, 3, 4],
      'h4': <int>[1, 3, 4, 5],
      'h5': <int>[1, 3],
    };
    history.forEach((String id, List<int> offsets) {
      for (final int offset in offsets) {
        final DateTime day = _today.subtract(Duration(days: offset));
        _completions.putIfAbsent(dayKey(day), () => <String>{}).add(id);
      }
    });
  }

  bool isCompleted(String habitId, DateTime date) {
    return _completions[dayKey(date)]?.contains(habitId) ?? false;
  }

  int completedOn(DateTime date) => _completions[dayKey(date)]?.length ?? 0;

  double progressFor(DateTime date) {
    if (_habits.isEmpty) {
      return 0;
    }
    return completedOn(date) / _habits.length;
  }

  void toggleCompletion(String habitId, DateTime date) {
    final Set<String> set =
        _completions.putIfAbsent(dayKey(date), () => <String>{});
    if (!set.remove(habitId)) {
      set.add(habitId);
    }
    notifyListeners();
  }

  void addHabit({
    required String name,
    required String emoji,
    required Color color,
  }) {
    _habits.add(
      Habit(
        id: 'h${_nextId++}',
        name: name,
        emoji: emoji,
        color: color,
      ),
    );
    notifyListeners();
  }

  void updateHabit(
    String id, {
    String? name,
    String? emoji,
    Color? color,
  }) {
    final int index = _habits.indexWhere((Habit h) => h.id == id);
    if (index == -1) {
      return;
    }
    _habits[index] =
        _habits[index].copyWith(name: name, emoji: emoji, color: color);
    notifyListeners();
  }

  void deleteHabit(String id) {
    _habits.removeWhere((Habit h) => h.id == id);
    for (final Set<String> ids in _completions.values) {
      ids.remove(id);
    }
    notifyListeners();
  }

  int currentStreak(String habitId) {
    DateTime day = _today;
    if (!isCompleted(habitId, day)) {
      day = day.subtract(const Duration(days: 1));
    }
    int streak = 0;
    while (isCompleted(habitId, day)) {
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int bestStreak() {
    int best = 0;
    for (final Habit habit in _habits) {
      final int streak = currentStreak(habit.id);
      if (streak > best) {
        best = streak;
      }
    }
    return best;
  }

  List<DayStat> weekStats() {
    return List<DayStat>.generate(7, (int index) {
      final DateTime day =
          dateOnly(_today.subtract(Duration(days: 6 - index)));
      return DayStat(
        date: day,
        done: completedOn(day),
        total: _habits.length,
      );
    });
  }

  double weekCompletionRate() {
    if (_habits.isEmpty) {
      return 0;
    }
    final List<DayStat> stats = weekStats();
    final int done = stats.fold<int>(0, (int sum, DayStat s) => sum + s.done);
    return done / (stats.length * _habits.length);
  }
}
