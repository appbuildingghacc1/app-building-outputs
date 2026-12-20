import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../theme.dart';
import '../utils/dates.dart';

@immutable
class DaySnapshot {
  const DaySnapshot({
    required this.date,
    required this.scheduled,
    required this.completed,
  });

  final DateTime date;
  final int scheduled;
  final int completed;

  double get ratio => scheduled == 0 ? 0 : completed / scheduled;

  bool get isPerfect => scheduled > 0 && completed == scheduled;
}

@immutable
class HabitWindowProgress {
  const HabitWindowProgress({
    required this.habit,
    required this.completed,
    required this.scheduled,
  });

  final Habit habit;
  final int completed;
  final int scheduled;

  double get ratio => scheduled == 0 ? 0 : completed / scheduled;
}

class HabitController extends ChangeNotifier {
  HabitController({DateTime? now, bool seed = true})
    : _today = dateOnly(now ?? DateTime.now()) {
    if (seed) {
      _seed();
    }
  }

  final DateTime _today;
  final List<Habit> _habits = [];
  final Map<String, Set<String>> _completions = {};
  int _nextId = 1;

  DateTime get today => _today;

  List<Habit> get habits => List.unmodifiable(_habits);

  List<Habit> get habitsByTime {
    final sorted = [..._habits]..sort(_compareHabits);
    return sorted;
  }

  int _compareHabits(Habit a, Habit b) {
    final timeOrder = a.time.index.compareTo(b.time.index);
    if (timeOrder != 0) {
      return timeOrder;
    }
    return a.name.toLowerCase().compareTo(b.name.toLowerCase());
  }

  void _seed() {
    final createdAt = addDays(_today, -20);
    _habits.addAll([
      Habit(
        id: 'seed-water',
        name: 'Drink 8 glasses of water',
        icon: Icons.water_drop_rounded,
        color: habitAccents[0].color,
        time: HabitTime.morning,
        weekdays: allWeekdays,
        createdAt: createdAt,
      ),
      Habit(
        id: 'seed-move',
        name: 'Move for 20 minutes',
        icon: Icons.directions_run_rounded,
        color: habitAccents[1].color,
        time: HabitTime.morning,
        weekdays: allWeekdays,
        createdAt: createdAt,
      ),
      Habit(
        id: 'seed-read',
        name: 'Read 10 pages',
        icon: Icons.menu_book_rounded,
        color: habitAccents[2].color,
        time: HabitTime.evening,
        weekdays: allWeekdays,
        createdAt: createdAt,
      ),
      Habit(
        id: 'seed-tidy',
        name: 'Tidy my workspace',
        icon: Icons.cleaning_services_rounded,
        color: habitAccents[4].color,
        time: HabitTime.evening,
        weekdays: const {
          DateTime.monday,
          DateTime.tuesday,
          DateTime.wednesday,
          DateTime.thursday,
          DateTime.friday,
        },
        createdAt: createdAt,
      ),
    ]);

    const thresholds = [8, 7, 7, 8];
    for (var offset = 20; offset >= 1; offset--) {
      final date = addDays(_today, -offset);
      for (var i = 0; i < _habits.length; i++) {
        final habit = _habits[i];
        if (!habit.isScheduledOn(date)) {
          continue;
        }
        final threshold = thresholds[i] - (offset > 7 ? 2 : 0);
        final score = (offset * 3 + i * 5 + 2) % 10;
        if (score < threshold) {
          _completions
              .putIfAbsent(dateKey(date), () => <String>{})
              .add(habit.id);
        }
      }
    }
  }

  List<Habit> activeHabitsFor(DateTime date) {
    final active = _habits.where((habit) => habit.isScheduledOn(date)).toList()
      ..sort(_compareHabits);
    return active;
  }

  bool isDone(String habitId, DateTime date) {
    return _completions[dateKey(date)]?.contains(habitId) ?? false;
  }

  bool toggle(String habitId, DateTime date) {
    final day = dateOnly(date);
    if (day.isAfter(_today)) {
      return false;
    }
    Habit? habit;
    for (final item in _habits) {
      if (item.id == habitId) {
        habit = item;
        break;
      }
    }
    if (habit == null || !habit.isScheduledOn(day)) {
      return false;
    }
    final key = dateKey(day);
    final doneIds = _completions.putIfAbsent(key, () => <String>{});
    final bool nowDone;
    if (doneIds.contains(habitId)) {
      doneIds.remove(habitId);
      nowDone = false;
    } else {
      doneIds.add(habitId);
      nowDone = true;
    }
    if (doneIds.isEmpty) {
      _completions.remove(key);
    }
    notifyListeners();
    return nowDone;
  }

  Habit addHabit({
    required String name,
    required IconData icon,
    required Color color,
    required HabitTime time,
    required Set<int> weekdays,
  }) {
    final habit = Habit(
      id: 'habit-${_nextId++}',
      name: _cleanName(name),
      icon: icon,
      color: color,
      time: time,
      weekdays: weekdays.isEmpty ? allWeekdays : weekdays,
      createdAt: _today,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void updateHabit(Habit habit) {
    final index = _habits.indexWhere((item) => item.id == habit.id);
    if (index == -1) {
      return;
    }
    _habits[index] = habit;
    notifyListeners();
  }

  void deleteHabit(String habitId) {
    _habits.removeWhere((habit) => habit.id == habitId);
    for (final doneIds in _completions.values) {
      doneIds.remove(habitId);
    }
    _completions.removeWhere((_, doneIds) => doneIds.isEmpty);
    notifyListeners();
  }

  String _cleanName(String value) =>
      value.trim().replaceAll(RegExp(r'\s+'), ' ');

  int scheduledCount(DateTime date) =>
      _habits.where((habit) => habit.isScheduledOn(date)).length;

  int completedCount(DateTime date) {
    var total = 0;
    for (final habit in _habits) {
      if (habit.isScheduledOn(date) && isDone(habit.id, date)) {
        total++;
      }
    }
    return total;
  }

  DaySnapshot snapshotFor(DateTime date) {
    final day = dateOnly(date);
    return DaySnapshot(
      date: day,
      scheduled: scheduledCount(day),
      completed: completedCount(day),
    );
  }

  List<DaySnapshot> windowEnding(DateTime end, int days) {
    final last = dateOnly(end);
    return [for (var i = days - 1; i >= 0; i--) snapshotFor(addDays(last, -i))];
  }

  List<DaySnapshot> lastDays(int days) => windowEnding(_today, days);

  double completionRate(List<DaySnapshot> snapshots) {
    var scheduled = 0;
    var completed = 0;
    for (final day in snapshots) {
      scheduled += day.scheduled;
      completed += day.completed;
    }
    return scheduled == 0 ? 0 : completed / scheduled;
  }

  int totalCheckIns(List<DaySnapshot> snapshots) {
    var total = 0;
    for (final day in snapshots) {
      total += day.completed;
    }
    return total;
  }

  int perfectDayCount(List<DaySnapshot> snapshots) =>
      snapshots.where((day) => day.isPerfect).length;

  int currentStreak(Habit habit, {DateTime? asOf, bool graceForToday = true}) {
    var cursor = dateOnly(asOf ?? _today);
    if (graceForToday &&
        isSameDate(cursor, _today) &&
        habit.isScheduledOn(cursor) &&
        !isDone(habit.id, cursor)) {
      cursor = addDays(cursor, -1);
    }
    var streak = 0;
    for (var i = 0; i < 3700; i++) {
      if (habit.isScheduledOn(cursor)) {
        if (isDone(habit.id, cursor)) {
          streak++;
          cursor = addDays(cursor, -1);
        } else {
          break;
        }
      } else {
        cursor = addDays(cursor, -1);
      }
    }
    return streak;
  }

  DateTime? _previousScheduledDate(Habit habit, DateTime date) {
    var cursor = addDays(date, -1);
    for (var i = 0; i < 7; i++) {
      if (habit.isScheduledOn(cursor)) {
        return cursor;
      }
      cursor = addDays(cursor, -1);
    }
    return null;
  }

  int bestStreak(Habit habit) {
    final doneDates = <DateTime>[];
    for (final entry in _completions.entries) {
      if (!entry.value.contains(habit.id)) {
        continue;
      }
      final date = dateFromKey(entry.key);
      if (date != null && habit.isScheduledOn(date)) {
        doneDates.add(date);
      }
    }
    doneDates.sort();
    final chainLengths = <String, int>{};
    var best = 0;
    for (final date in doneDates) {
      final previous = _previousScheduledDate(habit, date);
      final length =
          (previous == null ? 0 : chainLengths[dateKey(previous)] ?? 0) + 1;
      chainLengths[dateKey(date)] = length;
      if (length > best) {
        best = length;
      }
    }
    return best;
  }

  int bestStreakOverall() {
    var best = 0;
    for (final habit in _habits) {
      final value = bestStreak(habit);
      if (value > best) {
        best = value;
      }
    }
    return best;
  }

  List<HabitWindowProgress> habitProgressLastDays(int days) {
    final result = <HabitWindowProgress>[];
    for (final habit in _habits) {
      var scheduled = 0;
      var completed = 0;
      for (var i = 0; i < days; i++) {
        final date = addDays(_today, -i);
        if (!habit.isScheduledOn(date)) {
          continue;
        }
        scheduled++;
        if (isDone(habit.id, date)) {
          completed++;
        }
      }
      result.add(
        HabitWindowProgress(
          habit: habit,
          completed: completed,
          scheduled: scheduled,
        ),
      );
    }
    result.sort((a, b) {
      final ratioOrder = b.ratio.compareTo(a.ratio);
      if (ratioOrder != 0) {
        return ratioOrder;
      }
      return a.habit.name.toLowerCase().compareTo(b.habit.name.toLowerCase());
    });
    return result;
  }
}
