import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../habit_catalog.dart';
import '../models/habit.dart';
import '../utils/dates.dart';

@immutable
class DayCompletion {
  const DayCompletion({
    required this.date,
    required this.done,
    required this.total,
  });

  final DateTime date;
  final int done;
  final int total;

  double get rate => total == 0 ? 0 : done / total;

  bool get isComplete => total > 0 && done == total;
}

@immutable
class RemovedHabit {
  const RemovedHabit({required this.habit, required this.index});

  final Habit habit;
  final int index;
}

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime? now}) : _today = dateOnly(now ?? DateTime.now()) {
    _seed();
  }

  DateTime _today;
  int _nextId = 1;
  final List<Habit> _habits = [];

  DateTime get today => _today;

  UnmodifiableListView<Habit> get habits => UnmodifiableListView(_habits);

  int get habitCount => _habits.length;

  int get completedTodayCount =>
      _habits.where((habit) => habit.isDoneOn(_today)).length;

  double get todayProgress =>
      _habits.isEmpty ? 0 : completedTodayCount / _habits.length;

  bool get allDoneToday =>
      _habits.isNotEmpty && completedTodayCount == _habits.length;

  void refreshDay({DateTime? now}) {
    final next = dateOnly(now ?? DateTime.now());
    if (next != _today) {
      _today = next;
      notifyListeners();
    }
  }

  void toggleHabit(String habitId, {DateTime? on}) {
    final index = _habits.indexWhere((habit) => habit.id == habitId);
    if (index == -1) {
      return;
    }
    final day = dateOnly(on ?? _today);
    final habit = _habits[index];
    final nextCompleted = Set<String>.of(habit.completedOn);
    final key = dayKey(day);
    if (!nextCompleted.add(key)) {
      nextCompleted.remove(key);
    }
    _habits[index] = habit.copyWith(completedOn: nextCompleted);
    notifyListeners();
  }

  void addHabit(HabitDraft draft, {DateTime? now}) {
    final created = dateOnly(now ?? _today);
    _habits.add(
      Habit(
        id: 'habit-${_nextId++}',
        name: draft.name,
        note: draft.note,
        icon: draft.icon,
        color: draft.color,
        createdOn: created,
      ),
    );
    notifyListeners();
  }

  void updateHabit(String habitId, HabitDraft draft) {
    final index = _habits.indexWhere((habit) => habit.id == habitId);
    if (index == -1) {
      return;
    }
    _habits[index] = _habits[index].copyWith(
      name: draft.name,
      note: draft.note,
      icon: draft.icon,
      color: draft.color,
    );
    notifyListeners();
  }

  RemovedHabit? removeHabit(String habitId) {
    final index = _habits.indexWhere((habit) => habit.id == habitId);
    if (index == -1) {
      return null;
    }
    final removed = _habits.removeAt(index);
    notifyListeners();
    return RemovedHabit(habit: removed, index: index);
  }

  void restoreHabit(RemovedHabit removed) {
    final index =
        removed.index > _habits.length ? _habits.length : removed.index;
    _habits.insert(index, removed.habit);
    notifyListeners();
  }

  int currentStreak(Habit habit) {
    var cursor = _today;
    if (!habit.isDoneOn(cursor)) {
      cursor = addDays(cursor, -1);
    }
    var count = 0;
    while (habit.isDoneOn(cursor)) {
      count++;
      cursor = addDays(cursor, -1);
    }
    return count;
  }

  DayCompletion completionOn(DateTime day) {
    final target = dateOnly(day);
    final active = _habits.where((habit) => habit.isActiveOn(target)).toList();
    final done =
        active.where((habit) => habit.isDoneOn(target)).length;
    return DayCompletion(date: target, done: done, total: active.length);
  }

  List<DayCompletion> recentDays({int count = 7}) {
    return List.generate(
      count,
      (index) => completionOn(addDays(_today, index - (count - 1))),
    );
  }

  int weekDone({int count = 7}) =>
      recentDays(count: count).fold(0, (sum, day) => sum + day.done);

  int weekPossible({int count = 7}) =>
      recentDays(count: count).fold(0, (sum, day) => sum + day.total);

  double get weeklyRate {
    final possible = weekPossible();
    return possible == 0 ? 0 : weekDone() / possible;
  }

  int habitCheckIns(Habit habit, List<DayCompletion> days) => days
      .where((day) => habit.isActiveOn(day.date) && habit.isDoneOn(day.date))
      .length;

  int habitPossibleDays(Habit habit, List<DayCompletion> days) =>
      days.where((day) => habit.isActiveOn(day.date)).length;

  Set<String> _completedAt(List<int> offsets) =>
      offsets.map((offset) => dayKey(addDays(_today, offset))).toSet();

  void _seed() {
    final created = addDays(_today, -40);
    _habits.addAll([
      Habit(
        id: 'habit-${_nextId++}',
        name: 'Breathe & reset',
        note: 'Three slow rounds, anywhere',
        icon: habitIconOptions[0].icon,
        color: habitColorOptions[0].color,
        createdOn: created,
        completedOn: _completedAt([0, -1, -2, -3, -5]),
      ),
      Habit(
        id: 'habit-${_nextId++}',
        name: '10-minute walk',
        note: 'Step outside and leave your phone behind',
        icon: habitIconOptions[1].icon,
        color: habitColorOptions[2].color,
        createdOn: created,
        completedOn: _completedAt([-1, -2, -4, -6]),
      ),
      Habit(
        id: 'habit-${_nextId++}',
        name: 'Brain dump',
        note: 'Park tomorrow\'s worries on paper',
        icon: habitIconOptions[3].icon,
        color: habitColorOptions[3].color,
        createdOn: created,
        completedOn: _completedAt([-2, -3, -5, -6]),
      ),
      Habit(
        id: 'habit-${_nextId++}',
        name: 'Wind-down tea',
        note: 'Screens off 30 minutes before bed',
        icon: habitIconOptions[2].icon,
        color: habitColorOptions[4].color,
        createdOn: created,
        completedOn: _completedAt([0, -1, -2, -4, -6]),
      ),
    ]);
  }
}
