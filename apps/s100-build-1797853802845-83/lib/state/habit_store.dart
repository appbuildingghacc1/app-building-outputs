import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime? seedNow}) {
    _seed(seedNow ?? DateTime.now());
  }

  final List<Habit> _habits = <Habit>[];

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  int get totalHabits => _habits.length;

  int get completedToday {
    final today = DateTime.now();
    return _habits.where((habit) => habit.isCompletedOn(today)).length;
  }

  double get todayProgress =>
      totalHabits == 0 ? 0 : completedToday / totalHabits;

  bool get allDoneToday => totalHabits > 0 && completedToday == totalHabits;

  int get totalCheckIns =>
      _habits.fold(0, (sum, habit) => sum + habit.totalCheckIns);

  int get bestStreak {
    final today = DateTime.now();
    return _habits.fold(
      0,
      (best, habit) => math.max(best, habit.streakAsOf(today)),
    );
  }

  int completionsOn(DateTime day) =>
      _habits.where((habit) => habit.isCompletedOn(day)).length;

  int completionsLast7Days() {
    final today = dayOnly(DateTime.now());
    var sum = 0;
    for (var offset = 0; offset < 7; offset++) {
      sum += completionsOn(addDays(today, -offset));
    }
    return sum;
  }

  List<Habit> sortedByMomentum() {
    final today = DateTime.now();
    final copy = List<Habit>.of(_habits);
    copy.sort((a, b) {
      final streakCompare = b.streakAsOf(today).compareTo(a.streakAsOf(today));
      if (streakCompare != 0) return streakCompare;
      return b.totalCheckIns.compareTo(a.totalCheckIns);
    });
    return copy;
  }

  /// Adds or removes the completion for [habit] on [day].
  /// Returns true when the day is now marked complete.
  bool toggle(Habit habit, DateTime day) {
    final key = dateKey(day);
    if (habit.completedDays.contains(key)) {
      habit.completedDays.remove(key);
      notifyListeners();
      return false;
    }
    habit.completedDays.add(key);
    notifyListeners();
    return true;
  }

  void addHabit({required String name, required String emoji}) {
    final now = DateTime.now();
    _habits.add(
      Habit(
        id: 'h${now.microsecondsSinceEpoch}',
        name: name.trim(),
        emoji: emoji,
        createdAt: dayOnly(now),
      ),
    );
    notifyListeners();
  }

  void updateHabit(Habit habit, {required String name, required String emoji}) {
    habit.name = name.trim();
    habit.emoji = emoji;
    notifyListeners();
  }

  void deleteHabit(Habit habit) {
    _habits.remove(habit);
    notifyListeners();
  }

  void _seed(DateTime now) {
    final today = dayOnly(now);

    Set<String> daysAgo(Iterable<int> offsets) =>
        offsets.map((offset) => dateKey(addDays(today, -offset))).toSet();

    _habits.addAll(<Habit>[
      Habit(
        id: 'seed-water',
        name: 'Drink water',
        emoji: '💧',
        createdAt: addDays(today, -30),
        completedDays: daysAgo(<int>[
          0, 1, 2, 3, 5, 6, 7, 8, 10, 11, 12, 14, 15, 16, 18, 20, 22, 24, 25,
          27,
        ]),
      ),
      Habit(
        id: 'seed-walk',
        name: 'Walk for 10 minutes',
        emoji: '🏃',
        createdAt: addDays(today, -24),
        completedDays: daysAgo(<int>[
          1, 2, 4, 5, 7, 8, 9, 12, 13, 16, 18, 19, 21,
        ]),
      ),
      Habit(
        id: 'seed-read',
        name: 'Read 10 pages',
        emoji: '📖',
        createdAt: addDays(today, -18),
        completedDays: daysAgo(<int>[
          0, 1, 2, 4, 6, 7, 9, 11, 13, 14, 16, 17,
        ]),
      ),
      Habit(
        id: 'seed-tidy',
        name: 'Tidy your space',
        emoji: '🧹',
        createdAt: addDays(today, -10),
        completedDays: daysAgo(<int>[0, 2, 3, 6, 8, 10]),
      ),
    ]);
  }
}
