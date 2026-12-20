import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'models.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime Function()? clock}) : _clock = clock ?? DateTime.now {
    _seed();
  }

  final DateTime Function() _clock;
  final List<Habit> _habits = <Habit>[];
  int _nextId = 1;

  DateTime get today => dayOnly(_clock());

  List<Habit> get habits {
    final ordered = List<Habit>.of(_habits);
    mergeSort(
      ordered,
      compare: (a, b) {
        final byPeriod = a.period.index.compareTo(b.period.index);
        if (byPeriod != 0) return byPeriod;
        return 0;
      },
    );
    return List<Habit>.unmodifiable(ordered);
  }

  void _seed() {
    final now = today;
    final createdAt = now.subtract(const Duration(days: 8));
    final seeds = <_SeedHabit>[
      _SeedHabit(
        name: 'Drink a glass of water',
        icon: Icons.water_drop_outlined,
        period: HabitPeriod.morning,
        pastDaysAgo: const <int>[1, 2, 3, 4, 5, 6],
        doneToday: true,
      ),
      _SeedHabit(
        name: 'Stretch for five minutes',
        icon: Icons.self_improvement_outlined,
        period: HabitPeriod.morning,
        pastDaysAgo: const <int>[1, 2, 4, 5, 6],
        doneToday: true,
      ),
      _SeedHabit(
        name: 'Read ten pages',
        icon: Icons.menu_book_outlined,
        period: HabitPeriod.afternoon,
        pastDaysAgo: const <int>[1, 2, 3, 4, 6],
        doneToday: false,
      ),
      _SeedHabit(
        name: 'Walk for twenty minutes',
        icon: Icons.directions_walk_rounded,
        period: HabitPeriod.afternoon,
        pastDaysAgo: const <int>[2, 3, 4, 5],
        doneToday: false,
      ),
      _SeedHabit(
        name: "Plan tomorrow's top three",
        icon: Icons.edit_note_rounded,
        period: HabitPeriod.evening,
        pastDaysAgo: const <int>[1, 2, 3, 4, 5],
        doneToday: false,
      ),
    ];

    for (final seed in seeds) {
      final dates = <String>{};
      for (final daysAgo in seed.pastDaysAgo) {
        dates.add(dayKey(now.subtract(Duration(days: daysAgo))));
      }
      if (seed.doneToday) {
        dates.add(dayKey(now));
      }
      _habits.add(
        Habit(
          id: 'seed-${_nextId++}',
          name: seed.name,
          icon: seed.icon,
          period: seed.period,
          completedDates: dates,
          createdAt: createdAt,
        ),
      );
    }
  }

  bool isCompleted(Habit habit, DateTime date) => habit.isCompletedOn(date);

  int completedCount(DateTime date) {
    return _habits.where((habit) => habit.isCompletedOn(date)).length;
  }

  bool isDayComplete(DateTime date) {
    return _habits.isNotEmpty && _habits.every((habit) => habit.isCompletedOn(date));
  }

  bool toggleHabit(String habitId, DateTime date) {
    final index = _habits.indexWhere((habit) => habit.id == habitId);
    if (index == -1) return false;
    final habit = _habits[index];
    final key = dayKey(date);
    final dates = <String>{...habit.completedDates};
    final nowDone = !dates.remove(key);
    if (nowDone) dates.add(key);
    _habits[index] = habit.copyWith(completedDates: dates);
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
      name: name,
      icon: icon,
      period: period,
      completedDates: const <String>{},
      createdAt: today,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void updateHabit({
    required String id,
    required String name,
    required IconData icon,
    required HabitPeriod period,
  }) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1) return;
    _habits[index] = _habits[index].copyWith(name: name, icon: icon, period: period);
    notifyListeners();
  }

  HabitRemoval? deleteHabit(String id) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1) return null;
    final removed = _habits.removeAt(index);
    notifyListeners();
    return HabitRemoval(habit: removed, index: index);
  }

  void restoreHabit(HabitRemoval removal) {
    if (_habits.any((habit) => habit.id == removal.habit.id)) return;
    final index = removal.index.clamp(0, _habits.length);
    _habits.insert(index, removal.habit);
    notifyListeners();
  }

  int currentStreak(Habit habit, {DateTime? asOf}) {
    final reference = dayOnly(asOf ?? _clock());
    var cursor = habit.isCompletedOn(reference)
        ? reference
        : reference.subtract(const Duration(days: 1));
    var streak = 0;
    while (habit.isCompletedOn(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int get topStreak {
    var best = 0;
    for (final habit in _habits) {
      final streak = currentStreak(habit);
      if (streak > best) best = streak;
    }
    return best;
  }

  List<DayProgress> recentDays(int count) {
    final reference = today;
    return List<DayProgress>.generate(count, (index) {
      final date = reference.subtract(Duration(days: count - 1 - index));
      final eligible = _habits.where((habit) => !dayOnly(habit.createdAt).isAfter(date)).toList();
      final completed = eligible.where((habit) => habit.isCompletedOn(date)).length;
      return DayProgress(date: date, completed: completed, total: eligible.length);
    });
  }

  double completionRate(List<DayProgress> days) {
    var completed = 0;
    var total = 0;
    for (final day in days) {
      completed += day.completed;
      total += day.total;
    }
    if (total == 0) return 0;
    return completed / total;
  }

  int checkInsIn(List<DayProgress> days) {
    return days.fold(0, (sum, day) => sum + day.completed);
  }
}

class _SeedHabit {
  const _SeedHabit({
    required this.name,
    required this.icon,
    required this.period,
    required this.pastDaysAgo,
    required this.doneToday,
  });

  final String name;
  final IconData icon;
  final HabitPeriod period;
  final List<int> pastDaysAgo;
  final bool doneToday;
}
