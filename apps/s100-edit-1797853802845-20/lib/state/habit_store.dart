import 'dart:collection';

import 'package:flutter/material.dart';

import '../date_helpers.dart';
import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({bool seed = true}) {
    if (seed) {
      _seedHabits();
    }
  }

  final List<Habit> _habits = <Habit>[];

  UnmodifiableListView<Habit> get habits => UnmodifiableListView(_habits);

  bool get isEmpty => _habits.isEmpty;

  DateTime get today => dateOnly(DateTime.now());

  int get totalMinutes => _habits.fold(0, (sum, habit) => sum + habit.minutes);

  int get completedCountToday =>
      _habits.where((habit) => habit.isCompletedOn(today)).length;

  int get completedMinutesToday => _habits
      .where((habit) => habit.isCompletedOn(today))
      .fold(0, (sum, habit) => sum + habit.minutes);

  double get todayProgress =>
      totalMinutes == 0 ? 0 : completedMinutesToday / totalMinutes;

  List<DayProgress> get lastSevenDays {
    final end = today;
    return List<DayProgress>.generate(7, (index) {
      final day = addDays(end, index - 6);
      final done = _habits.where((habit) => habit.isCompletedOn(day)).toList();
      return DayProgress(
        date: day,
        completedHabits: done.length,
        totalHabits: _habits.length,
        minutes: done.fold(0, (sum, habit) => sum + habit.minutes),
      );
    });
  }

  int get checkInsThisWeek => lastSevenDays.fold(
        0,
        (sum, day) => sum + day.completedHabits,
      );

  int get minutesThisWeek => lastSevenDays.fold(
        0,
        (sum, day) => sum + day.minutes,
      );

  int get currentStreak {
    var cursor = today;
    if (!_hasCheckIn(cursor)) {
      cursor = addDays(today, -1);
      if (!_hasCheckIn(cursor)) {
        return 0;
      }
    }

    var streak = 0;
    while (_hasCheckIn(cursor)) {
      streak++;
      cursor = addDays(cursor, -1);
    }
    return streak;
  }

  bool _hasCheckIn(DateTime day) =>
      _habits.any((habit) => habit.isCompletedOn(day));

  void addHabit({
    required String title,
    required IconData icon,
    required int minutes,
  }) {
    final now = DateTime.now();
    _habits.insert(
      0,
      Habit(
        id: now.microsecondsSinceEpoch.toString(),
        title: title,
        icon: icon,
        minutes: minutes,
        createdAt: now,
      ),
    );
    notifyListeners();
  }

  void updateHabit(
    String id, {
    required String title,
    required IconData icon,
    required int minutes,
  }) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1) {
      return;
    }
    _habits[index] = _habits[index].copyWith(
      title: title,
      icon: icon,
      minutes: minutes,
    );
    notifyListeners();
  }

  void toggleToday(String id) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1) {
      return;
    }

    final habit = _habits[index];
    final key = dateKey(today);
    final dates = Set<String>.from(habit.completedDates);
    if (dates.contains(key)) {
      dates.remove(key);
    } else {
      dates.add(key);
    }
    _habits[index] = habit.copyWith(completedDates: dates);
    notifyListeners();
  }

  ({int index, Habit habit})? removeHabit(String id) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1) {
      return null;
    }
    final habit = _habits.removeAt(index);
    notifyListeners();
    return (index: index, habit: habit);
  }

  void restoreHabit(Habit habit, int index) {
    final safeIndex = index.clamp(0, _habits.length);
    _habits.insert(safeIndex, habit);
    notifyListeners();
  }

  void _seedHabits() {
    final now = DateTime.now();
    final base = dateOnly(now);

    Set<String> daysAgo(Set<int> offsets) => {
          for (final offset in offsets) dateKey(addDays(base, -offset)),
        };

    _habits.addAll(<Habit>[
      Habit(
        id: 'seed-breathing',
        title: 'Two-minute breathing',
        icon: Icons.air_rounded,
        minutes: 2,
        createdAt: addDays(base, -7),
        completedDates: daysAgo({1, 2, 3, 5}),
      ),
      Habit(
        id: 'seed-stretch',
        title: 'Stretch break',
        icon: Icons.self_improvement_rounded,
        minutes: 5,
        createdAt: addDays(base, -7),
        completedDates: daysAgo({1, 2, 4}),
      ),
      Habit(
        id: 'seed-walk',
        title: 'Step outside',
        icon: Icons.directions_walk_rounded,
        minutes: 8,
        createdAt: addDays(base, -7),
        completedDates: daysAgo({1, 3, 5, 6}),
      ),
      Habit(
        id: 'seed-tidy',
        title: 'Tidy one surface',
        icon: Icons.cleaning_services_rounded,
        minutes: 5,
        createdAt: addDays(base, -7),
        completedDates: daysAgo({2, 4, 5}),
      ),
    ]);
  }
}
