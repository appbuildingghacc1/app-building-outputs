import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../utils/date_helpers.dart';

/// In-memory source of truth for the habit list and today's checklist.
class HabitStore extends ChangeNotifier {
  HabitStore({bool seed = true}) {
    if (seed) {
      _seed();
    }
  }

  final List<Habit> _habits = <Habit>[];
  int _nextId = 0;

  List<Habit> get habits => List.unmodifiable(_habits);

  DateTime get today => DateTime.now();

  bool get isEmpty => _habits.isEmpty;

  int get completedToday =>
      _habits.where((habit) => habit.isDoneOn(today)).length;

  int get totalCount => _habits.length;

  double get progress =>
      _habits.isEmpty ? 0 : completedToday / _habits.length;

  bool get allDone => _habits.isNotEmpty && completedToday == _habits.length;

  /// Best current streak across all habits, used in the summary card.
  int get bestStreak {
    var best = 0;
    for (final habit in _habits) {
      final streak = habit.currentStreak(today);
      if (streak > best) best = streak;
    }
    return best;
  }

  void toggleHabit(String id) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1) return;
    _habits[index].toggle(today);
    notifyListeners();
  }

  void addHabit({
    required String name,
    required String emoji,
    required Color color,
  }) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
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

  /// Removes [id] and returns the removed habit (and its position) so the UI
  /// can offer an undo action.
  ({Habit habit, int index})? removeHabit(String id) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1) return null;
    final habit = _habits.removeAt(index);
    notifyListeners();
    return (habit: habit, index: index);
  }

  void restoreHabit(Habit habit, int index) {
    if (_habits.any((existing) => existing.id == habit.id)) return;
    final safeIndex = index.clamp(0, _habits.length);
    _habits.insert(safeIndex, habit);
    notifyListeners();
  }

  void _seed() {
    final now = DateTime.now();

    Habit make(
      String name,
      String emoji,
      Color color,
      List<int> completedDaysAgo,
    ) {
      final dates = <String>{
        for (final offset in completedDaysAgo) dateKey(daysAgo(now, offset)),
      };
      return Habit(
        id: 'habit-${_nextId++}',
        name: name,
        emoji: emoji,
        color: color,
        completedDates: dates,
      );
    }

    _habits.addAll(<Habit>[
      make('Drink water', '💧', const Color(0xFF2F80ED), [0, 1, 2, 3]),
      make('Read 10 pages', '📚', const Color(0xFF7B61FF), [1, 2, 3, 4]),
      make('Meditate', '🧘', const Color(0xFF12A594), [0, 1]),
      make('Move your body', '🏃', const Color(0xFFF2994A), const []),
    ]);
  }
}
