import 'package:flutter/foundation.dart';

import '../models/habit.dart';

@immutable
class DaySummary {
  const DaySummary({
    required this.day,
    required this.completed,
    required this.total,
  });

  final DateTime day;
  final int completed;
  final int total;

  double get ratio => total == 0 ? 0 : completed / total;
}

DateTime shiftCalendarDays(DateTime day, int offset) {
  return DateTime(day.year, day.month, day.day + offset);
}

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime Function()? clock, bool seed = true})
      : _clock = clock ?? DateTime.now {
    if (seed) {
      _seedDefaults();
    }
  }

  final DateTime Function() _clock;
  final List<Habit> _habits = <Habit>[];
  final Set<String> _completed = <String>{};
  int _nextId = 1;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  DateTime get today {
    final DateTime now = _clock();
    return DateTime(now.year, now.month, now.day);
  }

  int get totalHabits => _habits.length;

  int get todayDone => doneCount(today);

  double get todayProgress => progressFor(today);

  List<DaySummary> get recentWeek {
    return List<DaySummary>.generate(7, (int index) {
      final DateTime day = shiftCalendarDays(today, index - 6);
      return DaySummary(
        day: day,
        completed: doneCount(day),
        total: _habits.length,
      );
    });
  }

  bool get hasWeekActivity =>
      recentWeek.any((DaySummary summary) => summary.completed > 0);

  int get weekCompleted =>
      recentWeek.fold<int>(0, (int sum, DaySummary day) => sum + day.completed);

  int get weekPossible => _habits.length * 7;

  double get weekCompletionRate {
    if (weekPossible == 0) {
      return 0;
    }
    return weekCompleted / weekPossible;
  }

  int get perfectDays => recentWeek
      .where((DaySummary day) => day.total > 0 && day.completed == day.total)
      .length;

  int get currentStreak {
    if (_habits.isEmpty) {
      return 0;
    }
    DateTime cursor = today;
    if (doneCount(cursor) < _habits.length) {
      cursor = shiftCalendarDays(cursor, -1);
    }
    int streak = 0;
    while (doneCount(cursor) == _habits.length && streak < 3650) {
      streak += 1;
      cursor = shiftCalendarDays(cursor, -1);
    }
    return streak;
  }

  int habitStreak(String habitId) {
    DateTime cursor = today;
    if (!isDone(habitId, cursor)) {
      cursor = shiftCalendarDays(cursor, -1);
    }
    int streak = 0;
    while (isDone(habitId, cursor) && streak < 3650) {
      streak += 1;
      cursor = shiftCalendarDays(cursor, -1);
    }
    return streak;
  }

  bool isDone(String habitId, [DateTime? day]) {
    return _completed.contains(_completionKey(habitId, day ?? today));
  }

  int doneCount(DateTime day) {
    return _habits.where((Habit habit) => isDone(habit.id, day)).length;
  }

  double progressFor(DateTime day) {
    if (_habits.isEmpty) {
      return 0;
    }
    return doneCount(day) / _habits.length;
  }

  bool toggleHabit(String habitId, [DateTime? day]) {
    final String key = _completionKey(habitId, day ?? today);
    final bool wasDone = _completed.contains(key);
    if (wasDone) {
      _completed.remove(key);
    } else {
      _completed.add(key);
    }
    notifyListeners();
    return !wasDone;
  }

  void addHabit({
    required String name,
    required int iconIndex,
    required int paletteIndex,
  }) {
    final String trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    _habits.add(
      Habit(
        id: _newId(),
        name: trimmed,
        iconIndex: iconIndex,
        paletteIndex: paletteIndex,
        createdAt: today,
      ),
    );
    notifyListeners();
  }

  void updateHabit(
    Habit habit, {
    required String name,
    required int iconIndex,
    required int paletteIndex,
  }) {
    final int index = _habits.indexWhere((Habit item) => item.id == habit.id);
    if (index < 0) {
      return;
    }
    final String trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    _habits[index] = habit.copyWith(
      name: trimmed,
      iconIndex: iconIndex,
      paletteIndex: paletteIndex,
    );
    notifyListeners();
  }

  Habit? removeHabit(String habitId) {
    final int index = _habits.indexWhere((Habit habit) => habit.id == habitId);
    if (index < 0) {
      return null;
    }
    final Habit removed = _habits.removeAt(index);
    notifyListeners();
    return removed;
  }

  void restoreHabit(Habit habit, int index) {
    if (_habits.any((Habit item) => item.id == habit.id)) {
      return;
    }
    final int safeIndex = index.clamp(0, _habits.length).toInt();
    _habits.insert(safeIndex, habit);
    notifyListeners();
  }

  String _completionKey(String habitId, DateTime day) {
    return '$habitId|${_dayKey(day)}';
  }

  String _dayKey(DateTime day) {
    final String month = day.month.toString().padLeft(2, '0');
    final String date = day.day.toString().padLeft(2, '0');
    return '${day.year}-$month-$date';
  }

  String _newId() {
    final String id = 'habit-$_nextId';
    _nextId += 1;
    return id;
  }

  void _seedDefaults() {
    _habits.addAll(<Habit>[
      Habit(
        id: _newId(),
        name: 'Drink water',
        iconIndex: 0,
        paletteIndex: 0,
        createdAt: today,
      ),
      Habit(
        id: _newId(),
        name: 'Read 10 pages',
        iconIndex: 1,
        paletteIndex: 1,
        createdAt: today,
      ),
      Habit(
        id: _newId(),
        name: 'Move for 20 min',
        iconIndex: 2,
        paletteIndex: 2,
        createdAt: today,
      ),
      Habit(
        id: _newId(),
        name: 'Plan tomorrow',
        iconIndex: 3,
        paletteIndex: 3,
        createdAt: today,
      ),
    ]);
  }
}
