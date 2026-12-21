import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../utils/date_utils.dart';

class DayProgress {
  const DayProgress({
    required this.day,
    required this.completed,
    required this.total,
  });

  final DateTime day;
  final int completed;
  final int total;

  double get ratio => total == 0 ? 0 : completed / total;
}

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime? now}) : _today = dateOnly(now ?? DateTime.now()) {
    _seedStarterHabits();
  }

  final DateTime _today;
  final List<Habit> _habits = <Habit>[];
  int _nextId = 0;

  DateTime get today => _today;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get hasHabits => _habits.isNotEmpty;

  int get totalToday => _habits.length;

  int get completedToday =>
      _habits.where((Habit habit) => habit.isCompletedOn(_today)).length;

  int get remainingToday => totalToday - completedToday;

  double get todayProgress => totalToday == 0 ? 0 : completedToday / totalToday;

  bool get allDoneToday => hasHabits && completedToday == totalToday;

  List<DateTime> get lastSevenDays =>
      List<DateTime>.generate(7, (int index) => addDays(_today, index - 6));

  int get topStreak {
    var best = 0;
    for (final Habit habit in _habits) {
      final int streak = currentStreak(habit);
      if (streak > best) best = streak;
    }
    return best;
  }

  int get weekCompleted {
    var total = 0;
    for (final DateTime day in lastSevenDays) {
      total += completedOn(day);
    }
    return total;
  }

  int get weekTotal {
    var total = 0;
    for (final DateTime day in lastSevenDays) {
      total += habitsActiveOn(day);
    }
    return total;
  }

  double get weekRate => weekTotal == 0 ? 0 : weekCompleted / weekTotal;

  List<DayProgress> get lastSevenDayProgress => lastSevenDays
      .map((DateTime day) => progressFor(day))
      .toList(growable: false);

  void _seedStarterHabits() {
    final DateTime createdOn = addDays(_today, -30);
    final List<Habit> starters = <Habit>[
      Habit(
        id: _newId(),
        title: 'Two-minute breathing',
        note: 'Pause and take five slow breaths',
        icon: Icons.air_rounded,
        accent: habitAccents[0].color,
        period: HabitPeriod.morning,
        createdOn: createdOn,
      ),
      Habit(
        id: _newId(),
        title: 'Drink a glass of water',
        note: 'Rehydrate before the day speeds up',
        icon: Icons.water_drop_rounded,
        accent: habitAccents[1].color,
        period: HabitPeriod.morning,
        createdOn: createdOn,
      ),
      Habit(
        id: _newId(),
        title: 'Step outside',
        note: 'Ten minutes of daylight and fresh air',
        icon: Icons.directions_walk_rounded,
        accent: habitAccents[2].color,
        period: HabitPeriod.afternoon,
        createdOn: createdOn,
      ),
      Habit(
        id: _newId(),
        title: 'Unplug for 20 minutes',
        note: 'Leave your phone in another room',
        icon: Icons.phonelink_off_rounded,
        accent: habitAccents[3].color,
        period: HabitPeriod.afternoon,
        createdOn: createdOn,
      ),
      Habit(
        id: _newId(),
        title: 'Write one good thing',
        note: 'A single line about what went well',
        icon: Icons.edit_note_rounded,
        accent: habitAccents[4].color,
        period: HabitPeriod.evening,
        createdOn: createdOn,
      ),
    ];

    const Map<int, List<int>> sampleWeek = <int, List<int>>{
      -6: <int>[0, 1, 2, 4],
      -5: <int>[0, 1, 2, 3, 4],
      -4: <int>[1, 2, 4],
      -3: <int>[0, 1, 2, 3, 4],
      -2: <int>[0, 1, 3, 4],
      -1: <int>[0, 1, 2, 3],
    };

    sampleWeek.forEach((int offset, List<int> indexes) {
      final int key = dayKey(addDays(_today, offset));
      for (final int index in indexes) {
        starters[index].completedDays.add(key);
      }
    });

    _habits.addAll(starters);
  }

  String _newId() => 'habit_${_nextId++}';

  Habit? byId(String id) {
    for (final Habit habit in _habits) {
      if (habit.id == id) return habit;
    }
    return null;
  }

  bool toggleHabit(String id) {
    final Habit? habit = byId(id);
    if (habit == null) return false;
    final int key = dayKey(_today);
    final bool nowDone;
    if (habit.completedDays.contains(key)) {
      habit.completedDays.remove(key);
      nowDone = false;
    } else {
      habit.completedDays.add(key);
      nowDone = true;
    }
    notifyListeners();
    return nowDone;
  }

  Habit addHabit({
    required String title,
    required String note,
    required IconData icon,
    required Color accent,
    required HabitPeriod period,
  }) {
    final Habit habit = Habit(
      id: _newId(),
      title: title.trim(),
      note: note.trim(),
      icon: icon,
      accent: accent,
      period: period,
      createdOn: _today,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void updateHabit({
    required String id,
    required String title,
    required String note,
    required IconData icon,
    required Color accent,
    required HabitPeriod period,
  }) {
    final Habit? habit = byId(id);
    if (habit == null) return;
    habit
      ..title = title.trim()
      ..note = note.trim()
      ..icon = icon
      ..accent = accent
      ..period = period;
    notifyListeners();
  }

  ({Habit habit, int index})? removeHabit(String id) {
    final int index = _habits.indexWhere((Habit habit) => habit.id == id);
    if (index < 0) return null;
    final Habit habit = _habits.removeAt(index);
    notifyListeners();
    return (habit: habit, index: index);
  }

  void restoreHabit(Habit habit, int index) {
    if (_habits.any((Habit item) => item.id == habit.id)) return;
    final int safeIndex = index < 0
        ? 0
        : index > _habits.length
            ? _habits.length
            : index;
    _habits.insert(safeIndex, habit);
    notifyListeners();
  }

  int currentStreak(Habit habit) {
    DateTime day = _today;
    if (!habit.isCompletedOn(day)) {
      day = addDays(day, -1);
    }
    var streak = 0;
    while (habit.isCompletedOn(day)) {
      streak++;
      day = addDays(day, -1);
    }
    return streak;
  }

  int habitsActiveOn(DateTime day) =>
      _habits.where((Habit habit) => !habit.createdOn.isAfter(day)).length;

  int completedOn(DateTime day) => _habits
      .where((Habit habit) =>
          !habit.createdOn.isAfter(day) && habit.isCompletedOn(day))
      .length;

  DayProgress progressFor(DateTime day) {
    return DayProgress(
      day: day,
      completed: completedOn(day),
      total: habitsActiveOn(day),
    );
  }

  int weekCountFor(Habit habit) {
    var count = 0;
    for (final DateTime day in lastSevenDays) {
      if (!habit.createdOn.isAfter(day) && habit.isCompletedOn(day)) {
        count++;
      }
    }
    return count;
  }

  int weekOpportunitiesFor(Habit habit) => lastSevenDays
      .where((DateTime day) => !habit.createdOn.isAfter(day))
      .length;
}
