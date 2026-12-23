import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime? now}) : _today = _dateOnly(now ?? DateTime.now()) {
    _seed();
  }

  final DateTime _today;
  final List<Habit> _habits = [];
  final Map<String, Set<String>> _completedByDate = {};
  int _nextId = 1;

  DateTime get today => _today;

  List<Habit> get habits => List.unmodifiable(_habits);

  int get totalHabits => _habits.length;

  List<DateTime> get lastSevenDays => [
        for (var offset = 6; offset >= 0; offset--) _addDays(_today, -offset),
      ];

  List<Habit> habitsForPeriod(HabitPeriod period) =>
      _habits.where((habit) => habit.period == period).toList(growable: false);

  int completedOn(DateTime day) {
    final done = _completedByDate[_dateKey(day)];
    if (done == null || done.isEmpty) {
      return 0;
    }
    return _habits.where((habit) => done.contains(habit.id)).length;
  }

  int get todayCompleted => completedOn(_today);

  double completionRateOn(DateTime day) {
    if (_habits.isEmpty) {
      return 0;
    }
    return completedOn(day) / _habits.length;
  }

  double get todayProgress => completionRateOn(_today);

  bool isCompleted(Habit habit, [DateTime? day]) {
    final done = _completedByDate[_dateKey(day ?? _today)];
    return done != null && done.contains(habit.id);
  }

  int currentStreak(Habit habit) {
    var cursor = isCompleted(habit) ? _today : _addDays(_today, -1);
    var streak = 0;
    while (streak < 366 && isCompleted(habit, cursor)) {
      streak++;
      cursor = _addDays(cursor, -1);
    }
    return streak;
  }

  int get bestCurrentStreak {
    var best = 0;
    for (final habit in _habits) {
      final streak = currentStreak(habit);
      if (streak > best) {
        best = streak;
      }
    }
    return best;
  }

  int completedDaysInLastSeven(Habit habit) {
    var count = 0;
    for (final day in lastSevenDays) {
      if (isCompleted(habit, day)) {
        count++;
      }
    }
    return count;
  }

  double get weeklyCompletionRate {
    if (_habits.isEmpty) {
      return 0;
    }
    var completed = 0;
    for (final day in lastSevenDays) {
      completed += completedOn(day);
    }
    return completed / (_habits.length * 7);
  }

  bool toggleHabit(String habitId) {
    final exists = _habits.any((habit) => habit.id == habitId);
    if (!exists) {
      return false;
    }
    final key = _dateKey(_today);
    final done = _completedByDate.putIfAbsent(key, () => <String>{});
    final nowDone = !done.contains(habitId);
    if (nowDone) {
      done.add(habitId);
    } else {
      done.remove(habitId);
      if (done.isEmpty) {
        _completedByDate.remove(key);
      }
    }
    notifyListeners();
    return nowDone;
  }

  Habit addHabit({
    required String name,
    required IconData icon,
    required HabitPeriod period,
  }) {
    final habit = Habit(
      id: 'habit-${_nextId++}',
      name: _cleanName(name),
      icon: icon,
      period: period,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  Habit? updateHabit(
    String habitId, {
    required String name,
    required IconData icon,
    required HabitPeriod period,
  }) {
    final index = _habits.indexWhere((habit) => habit.id == habitId);
    if (index == -1) {
      return null;
    }
    final updated = _habits[index].copyWith(
      name: _cleanName(name),
      icon: icon,
      period: period,
    );
    _habits[index] = updated;
    notifyListeners();
    return updated;
  }

  HabitRemoval? removeHabit(String habitId) {
    final index = _habits.indexWhere((habit) => habit.id == habitId);
    if (index == -1) {
      return null;
    }
    final habit = _habits[index];
    final completedDates = <String>{
      for (final entry in _completedByDate.entries)
        if (entry.value.contains(habitId)) entry.key,
    };
    final removal = HabitRemoval(
      habit: habit,
      index: index,
      completedDates: Set.unmodifiable(completedDates),
    );
    for (final entry in _completedByDate.entries) {
      entry.value.remove(habitId);
    }
    _completedByDate.removeWhere((_, ids) => ids.isEmpty);
    _habits.removeAt(index);
    notifyListeners();
    return removal;
  }

  void restoreHabit(HabitRemoval removal) {
    if (_habits.any((habit) => habit.id == removal.habit.id)) {
      return;
    }
    final index = removal.index.clamp(0, _habits.length);
    _habits.insert(index, removal.habit);
    for (final key in removal.completedDates) {
      _completedByDate.putIfAbsent(key, () => <String>{}).add(removal.habit.id);
    }
    notifyListeners();
  }

  void _seed() {
    const seeds = [
      _SeedHabit(
        name: 'Drink a glass of water',
        icon: Icons.water_drop_rounded,
        period: HabitPeriod.morning,
        history: [true, true, true, true, true, true],
        doneToday: true,
      ),
      _SeedHabit(
        name: 'Stretch for five minutes',
        icon: Icons.self_improvement_rounded,
        period: HabitPeriod.morning,
        history: [true, true, false, true, true, true],
        doneToday: false,
      ),
      _SeedHabit(
        name: 'Take a short walk',
        icon: Icons.directions_walk_rounded,
        period: HabitPeriod.afternoon,
        history: [false, true, true, false, true, true],
        doneToday: true,
      ),
      _SeedHabit(
        name: 'Read ten pages',
        icon: Icons.menu_book_rounded,
        period: HabitPeriod.evening,
        history: [true, true, true, true, false, true],
        doneToday: false,
      ),
      _SeedHabit(
        name: 'Unplug an hour before bed',
        icon: Icons.bedtime_rounded,
        period: HabitPeriod.evening,
        history: [false, true, false, true, false, true],
        doneToday: false,
      ),
    ];

    for (final seed in seeds) {
      final habit = Habit(
        id: 'habit-${_nextId++}',
        name: seed.name,
        icon: seed.icon,
        period: seed.period,
      );
      _habits.add(habit);
      for (var index = 0; index < seed.history.length; index++) {
        if (seed.history[index]) {
          _markCompleted(habit.id, _addDays(_today, -(index + 1)));
        }
      }
      if (seed.doneToday) {
        _markCompleted(habit.id, _today);
      }
    }
  }

  void _markCompleted(String habitId, DateTime day) {
    _completedByDate.putIfAbsent(_dateKey(day), () => <String>{}).add(habitId);
  }

  String _cleanName(String name) {
    final cleaned = name.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (cleaned.isEmpty) {
      throw ArgumentError.value(name, 'name', 'Habit name cannot be empty');
    }
    return cleaned;
  }

  static DateTime _dateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  static DateTime _addDays(DateTime value, int days) =>
      DateTime(value.year, value.month, value.day + days);

  static String _dateKey(DateTime value) {
    final date = _dateOnly(value);
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }
}

class _SeedHabit {
  const _SeedHabit({
    required this.name,
    required this.icon,
    required this.period,
    required this.history,
    required this.doneToday,
  });

  final String name;
  final IconData icon;
  final HabitPeriod period;
  final List<bool> history;
  final bool doneToday;
}
