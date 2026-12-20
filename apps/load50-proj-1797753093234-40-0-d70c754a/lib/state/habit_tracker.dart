import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../utils/dates.dart';

class RemovedHabit {
  const RemovedHabit({
    required this.habit,
    required this.index,
    required this.doneDayKeys,
  });

  final Habit habit;
  final int index;
  final List<String> doneDayKeys;
}

class HabitTracker extends ChangeNotifier {
  HabitTracker({DateTime? now, bool seedSamples = true}) {
    _today = dateOnly(now ?? DateTime.now());
    _selectedDate = _today;
    if (seedSamples) {
      _seedSamples();
    }
  }

  late final DateTime _today;
  late DateTime _selectedDate;
  final List<Habit> _habits = <Habit>[];
  final Map<String, Set<String>> _doneByDay = <String, Set<String>>{};
  int _nextId = 1;

  DateTime get today => _today;

  DateTime get selectedDate => _selectedDate;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get hasHabits => _habits.isNotEmpty;

  List<DateTime> get lastSevenDays {
    return <DateTime>[
      for (var i = 6; i >= 0; i--) addDays(_today, -i),
    ];
  }

  Habit? habitById(String id) {
    for (final habit in _habits) {
      if (habit.id == id) {
        return habit;
      }
    }
    return null;
  }

  List<Habit> habitsOn(DateTime day) {
    final target = dateOnly(day);
    return _habits
        .where((habit) => !habit.createdAt.isAfter(target))
        .toList(growable: false);
  }

  bool isDone(String habitId, DateTime day) {
    return _doneByDay[dayKey(day)]?.contains(habitId) ?? false;
  }

  int completedOn(DateTime day) {
    final done = _doneByDay[dayKey(day)];
    if (done == null) {
      return 0;
    }
    final target = dateOnly(day);
    var count = 0;
    for (final habit in _habits) {
      if (!habit.createdAt.isAfter(target) && done.contains(habit.id)) {
        count++;
      }
    }
    return count;
  }

  int totalOn(DateTime day) => habitsOn(day).length;

  bool allDoneOn(DateTime day) {
    final total = totalOn(day);
    return total > 0 && completedOn(day) == total;
  }

  void selectDate(DateTime date) {
    final target = dateOnly(date);
    if (target.isAfter(_today) || isSameDay(target, _selectedDate)) {
      return;
    }
    _selectedDate = target;
    notifyListeners();
  }

  void goToToday() => selectDate(_today);

  void toggleHabit(String habitId, DateTime day) {
    final habit = habitById(habitId);
    if (habit == null) {
      return;
    }
    final target = dateOnly(day);
    if (target.isBefore(habit.createdAt) || target.isAfter(_today)) {
      return;
    }
    final key = dayKey(target);
    final done = _doneByDay.putIfAbsent(key, () => <String>{});
    if (!done.remove(habitId)) {
      done.add(habitId);
    }
    if (done.isEmpty) {
      _doneByDay.remove(key);
    }
    notifyListeners();
  }

  Habit addHabit({
    required String name,
    required String cue,
    required IconData icon,
    required HabitAccent accent,
  }) {
    final habit = Habit(
      id: 'habit-${_nextId++}',
      name: name.trim(),
      cue: cue.trim(),
      icon: icon,
      accent: accent,
      createdAt: _today,
    );
    _habits.add(habit);
    _selectedDate = _today;
    notifyListeners();
    return habit;
  }

  void updateHabit(Habit updated) {
    final index = _habits.indexWhere((habit) => habit.id == updated.id);
    if (index == -1) {
      return;
    }
    _habits[index] = updated;
    notifyListeners();
  }

  RemovedHabit? removeHabit(String habitId) {
    final index = _habits.indexWhere((habit) => habit.id == habitId);
    if (index == -1) {
      return null;
    }
    final habit = _habits.removeAt(index);
    final doneDayKeys = <String>[];
    _doneByDay.forEach((key, ids) {
      if (ids.remove(habitId)) {
        doneDayKeys.add(key);
      }
    });
    _doneByDay.removeWhere((key, ids) => ids.isEmpty);
    notifyListeners();
    return RemovedHabit(
      habit: habit,
      index: index,
      doneDayKeys: doneDayKeys,
    );
  }

  void restoreHabit(RemovedHabit removed) {
    if (habitById(removed.habit.id) != null) {
      return;
    }
    var index = removed.index;
    if (index > _habits.length) {
      index = _habits.length;
    }
    _habits.insert(index, removed.habit);
    for (final key in removed.doneDayKeys) {
      _doneByDay.putIfAbsent(key, () => <String>{}).add(removed.habit.id);
    }
    notifyListeners();
  }

  int currentStreak(Habit habit) {
    var cursor = _today;
    if (!isDone(habit.id, cursor)) {
      cursor = addDays(cursor, -1);
    }
    var count = 0;
    while (!cursor.isBefore(habit.createdAt) && isDone(habit.id, cursor)) {
      count++;
      cursor = addDays(cursor, -1);
    }
    return count;
  }

  int bestStreak(Habit habit) {
    final doneDays = <DateTime>[];
    _doneByDay.forEach((key, ids) {
      if (ids.contains(habit.id)) {
        doneDays.add(dateOnly(DateTime.parse(key)));
      }
    });
    doneDays.sort();
    var best = 0;
    var run = 0;
    DateTime? previous;
    for (final day in doneDays) {
      if (previous != null && isSameDay(addDays(previous, 1), day)) {
        run++;
      } else {
        run = 1;
      }
      if (run > best) {
        best = run;
      }
      previous = day;
    }
    return best;
  }

  int scheduledSlotsLastSeven(Habit habit) {
    return lastSevenDays.where((day) => !habit.createdAt.isAfter(day)).length;
  }

  int checksLastSeven(Habit habit) {
    return lastSevenDays
        .where((day) => !habit.createdAt.isAfter(day) && isDone(habit.id, day))
        .length;
  }

  int get checksThisWeek {
    return lastSevenDays.fold<int>(
      0,
      (sum, day) => sum + completedOn(day),
    );
  }

  int get slotsThisWeek {
    return lastSevenDays.fold<int>(0, (sum, day) => sum + totalOn(day));
  }

  double get weekCompletionRate {
    final slots = slotsThisWeek;
    return slots == 0 ? 0 : checksThisWeek / slots;
  }

  int get perfectDaysThisWeek {
    return lastSevenDays.where(allDoneOn).length;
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

  void _markDone(String habitId, DateTime day) {
    _doneByDay.putIfAbsent(dayKey(day), () => <String>{}).add(habitId);
  }

  void _seedSamples() {
    final createdAt = addDays(_today, -30);
    _habits.addAll(<Habit>[
      Habit(
        id: 'seed-water',
        name: 'Drink water',
        cue: '8 glasses through the day',
        icon: Icons.water_drop_rounded,
        accent: HabitAccent.emerald,
        createdAt: createdAt,
      ),
      Habit(
        id: 'seed-stretch',
        name: 'Morning stretch',
        cue: '5 minutes after waking',
        icon: Icons.self_improvement_rounded,
        accent: HabitAccent.amber,
        createdAt: createdAt,
      ),
      Habit(
        id: 'seed-read',
        name: 'Read 10 pages',
        cue: 'Before bed, phone away',
        icon: Icons.menu_book_rounded,
        accent: HabitAccent.violet,
        createdAt: createdAt,
      ),
      Habit(
        id: 'seed-walk',
        name: 'Evening walk',
        cue: '20 minutes outside',
        icon: Icons.directions_walk_rounded,
        accent: HabitAccent.sky,
        createdAt: createdAt,
      ),
    ]);

    const Map<String, List<int>> history = <String, List<int>>{
      'seed-water': <int>[1, 2, 3, 4, 5, 6, 8, 9, 10, 11, 12, 13],
      'seed-stretch': <int>[1, 3, 4, 5, 6, 8, 9, 10, 11, 12, 14],
      'seed-read': <int>[1, 2, 3, 5, 6, 7, 8, 10, 11, 12, 13],
      'seed-walk': <int>[2, 3, 4, 6, 7, 9, 10, 11, 13, 14],
    };

    history.forEach((habitId, daysAgoList) {
      for (final daysAgo in daysAgoList) {
        _markDone(habitId, addDays(_today, -daysAgo));
      }
    });
  }
}
