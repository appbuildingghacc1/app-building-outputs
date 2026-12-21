import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';

@immutable
class DayProgress {
  const DayProgress({
    required this.date,
    required this.completed,
    required this.total,
  });

  final DateTime date;
  final int completed;
  final int total;

  double get ratio => total == 0 ? 0 : completed / total;

  bool get isComplete => total > 0 && completed == total;
}

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime? now}) : _fixedNow = now {
    _habits.addAll(_seedHabits);
    _seedHistory();
  }

  final DateTime? _fixedNow;
  final List<Habit> _habits = <Habit>[];
  final Map<String, Set<String>> _completions = <String, Set<String>>{};

  ThemeMode _themeMode = ThemeMode.system;
  bool _hapticsEnabled = true;
  int _nextId = 5;

  static const List<Habit> _seedHabits = <Habit>[
    Habit(
      id: 'morning-walk',
      title: 'Morning walk',
      icon: Icons.directions_walk_rounded,
    ),
    Habit(
      id: 'drink-water',
      title: 'Drink water',
      icon: Icons.water_drop_rounded,
    ),
    Habit(
      id: 'read-pages',
      title: 'Read 10 pages',
      icon: Icons.auto_stories_rounded,
    ),
    Habit(
      id: 'breathing-break',
      title: 'Breathing break',
      icon: Icons.self_improvement_rounded,
    ),
  ];

  DateTime get now => _fixedNow ?? DateTime.now();

  DateTime get today {
    final current = now;
    return DateTime(current.year, current.month, current.day);
  }

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  ThemeMode get themeMode => _themeMode;

  bool get hapticsEnabled => _hapticsEnabled;

  int get completedToday => completedCountFor(today);

  int get remainingToday => _habits.length - completedToday;

  double get todayProgress =>
      _habits.isEmpty ? 0 : completedToday / _habits.length;

  bool get isTodayComplete =>
      _habits.isNotEmpty && completedToday == _habits.length;

  int get currentStreak {
    var day = today;
    if (completedCountFor(day) == 0) {
      day = DateTime(day.year, day.month, day.day - 1);
    }

    var streak = 0;
    while (completedCountFor(day) > 0 && streak < 366) {
      streak++;
      day = DateTime(day.year, day.month, day.day - 1);
    }
    return streak;
  }

  int get perfectDays {
    var total = 0;
    for (final entry in _completions.entries) {
      if (_habits.isNotEmpty && entry.value.length == _habits.length) {
        total++;
      }
    }
    return total;
  }

  int get totalCheckIns {
    var total = 0;
    for (final set in _completions.values) {
      total += set.length;
    }
    return total;
  }

  double get weeklyCompletion {
    if (_habits.isEmpty) return 0;
    var completed = 0;
    for (final day in week) {
      completed += day.completed;
    }
    return completed / (_habits.length * week.length);
  }

  List<DayProgress> get week {
    final current = today;
    return List<DayProgress>.generate(7, (index) {
      final date =
          DateTime(current.year, current.month, current.day - (6 - index));
      return DayProgress(
        date: date,
        completed: completedCountFor(date),
        total: _habits.length,
      );
    });
  }

  bool isCompleted(String habitId, [DateTime? date]) {
    return _completions[_key(date ?? today)]?.contains(habitId) ?? false;
  }

  int completedCountFor(DateTime date) {
    return _completions[_key(date)]?.length ?? 0;
  }

  void toggleHabit(String habitId) {
    if (!_habits.any((habit) => habit.id == habitId)) return;

    final set = _completions.putIfAbsent(_key(today), () => <String>{});
    if (!set.remove(habitId)) {
      set.add(habitId);
    }

    if (_hapticsEnabled) {
      HapticFeedback.selectionClick();
    }
    notifyListeners();
  }

  void addHabit(String title, IconData icon) {
    final value = title.trim();
    if (value.isEmpty) return;

    _habits.add(
      Habit(
        id: 'habit-${_nextId++}',
        title: value,
        icon: icon,
      ),
    );
    if (_hapticsEnabled) {
      HapticFeedback.mediumImpact();
    }
    notifyListeners();
  }

  void removeHabit(String habitId) {
    final index = _habits.indexWhere((habit) => habit.id == habitId);
    if (index == -1) return;

    _habits.removeAt(index);
    for (final set in _completions.values) {
      set.remove(habitId);
    }
    notifyListeners();
  }

  void resetToday() {
    _completions.remove(_key(today));
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
  }

  void setHapticsEnabled(bool enabled) {
    if (_hapticsEnabled == enabled) return;
    _hapticsEnabled = enabled;
    if (enabled) {
      HapticFeedback.selectionClick();
    }
    notifyListeners();
  }

  void _seedHistory() {
    final current = today;
    for (var offset = 1; offset <= 6; offset++) {
      final date = DateTime(current.year, current.month, current.day - offset);
      final set = <String>{};
      final count = 2 + ((offset + date.day) % 3);
      final safeCount = count > _habits.length ? _habits.length : count;
      for (var i = 0; i < safeCount; i++) {
        set.add(_habits[(i + offset) % _habits.length].id);
      }
      _completions[_key(date)] = set;
    }
  }

  static String _key(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }
}
