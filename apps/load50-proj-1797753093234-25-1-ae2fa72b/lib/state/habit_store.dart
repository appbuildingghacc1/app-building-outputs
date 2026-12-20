import 'package:flutter/foundation.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore() {
    _seed();
  }

  final List<Habit> _habits = <Habit>[];
  final DateTime today = dateOnly(DateTime.now());
  int _nextId = 0;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  int get totalCount => _habits.length;

  int get completedToday =>
      _habits.where((habit) => habit.isDone(today)).length;

  double get todayProgress => totalCount == 0 ? 0 : completedToday / totalCount;

  bool get allDoneToday => totalCount > 0 && completedToday == totalCount;

  int get remainingToday => totalCount - completedToday;

  String get todayMessage {
    if (totalCount == 0) {
      return 'Add a habit to start your daily rhythm.';
    }
    if (allDoneToday) {
      return 'Every habit checked off. Nicely done.';
    }
    if (completedToday == 0) {
      return 'One small check is enough to begin.';
    }
    if (remainingToday == 1) {
      return 'One habit left for today.';
    }
    return '$remainingToday habits left for today.';
  }

  int get weekCompleted {
    var total = 0;
    for (final summary in lastSevenDays()) {
      total += summary.completed;
    }
    return total;
  }

  int get weekPossible {
    var total = 0;
    for (final summary in lastSevenDays()) {
      total += summary.total;
    }
    return total;
  }

  double get weekProgress =>
      weekPossible == 0 ? 0 : weekCompleted / weekPossible;

  void addHabit(String name, String emoji) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    _habits.add(
      Habit(
        id: 'habit-${_nextId++}',
        name: trimmed,
        emoji: emoji,
        createdAt: today,
      ),
    );
    notifyListeners();
  }

  void removeHabit(String id) {
    final before = _habits.length;
    _habits.removeWhere((habit) => habit.id == id);
    if (_habits.length != before) {
      notifyListeners();
    }
  }

  bool toggleToday(String id) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1) {
      return false;
    }
    final habit = _habits[index];
    final key = dayKey(today);
    final nowDone = !habit.completedDates.contains(key);
    if (nowDone) {
      habit.completedDates.add(key);
    } else {
      habit.completedDates.remove(key);
    }
    notifyListeners();
    return nowDone;
  }

  Habit? habitById(String id) {
    for (final habit in _habits) {
      if (habit.id == id) {
        return habit;
      }
    }
    return null;
  }

  List<DaySummary> lastSevenDays() {
    return [
      for (var offset = 6; offset >= 0; offset -= 1)
        _summaryFor(DateTime(today.year, today.month, today.day - offset)),
    ];
  }

  DaySummary _summaryFor(DateTime day) {
    final scheduled = _habits.where((habit) => !habit.createdAt.isAfter(day));
    final total = scheduled.length;
    final completed = scheduled.where((habit) => habit.isDone(day)).length;
    return DaySummary(day: day, completed: completed, total: total);
  }

  void _seed() {
    Habit seed(
      String name,
      String emoji,
      int history, {
      required bool todayDone,
    }) {
      final dates = <DateTime>[];
      if (todayDone) {
        dates.add(today);
      }
      for (var offset = 1; offset <= history; offset += 1) {
        dates.add(DateTime(today.year, today.month, today.day - offset));
      }
      return Habit(
        id: 'habit-${_nextId++}',
        name: name,
        emoji: emoji,
        createdAt: DateTime(today.year, today.month, today.day - 14),
        completedOn: dates,
      );
    }

    _habits.addAll([
      seed('Morning walk', '🚶', 5, todayDone: true),
      seed('Read 10 pages', '📖', 3, todayDone: false),
      seed('Drink water', '💧', 8, todayDone: true),
      seed('Meditate', '🧘', 0, todayDone: false),
    ]);
  }
}
