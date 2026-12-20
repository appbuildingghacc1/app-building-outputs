import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

String dayKey(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

String longDate(DateTime date) {
  const weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  const months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  return '${weekdays[date.weekday - 1]}, ${months[date.month - 1]} ${date.day}';
}

String shortWeekday(DateTime date) {
  const labels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  return labels[date.weekday - 1];
}

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.icon,
    Set<String>? completedDays,
  }) : completedDays = completedDays ?? <String>{};

  final String id;
  String name;
  IconData icon;
  final Set<String> completedDays;

  bool isDone(DateTime day) => completedDays.contains(dayKey(day));

  int currentStreak(DateTime today) {
    var cursor = dateOnly(today);
    if (!isDone(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (isDone(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int bestStreak() {
    if (completedDays.isEmpty) return 0;
    final days = completedDays.map(DateTime.parse).toList()..sort();
    var best = 1;
    var current = 1;
    for (var i = 1; i < days.length; i++) {
      final gap = days[i].difference(days[i - 1]).inDays;
      if (gap == 1) {
        current++;
      } else if (gap > 1) {
        current = 1;
      }
      best = math.max(best, current);
    }
    return best;
  }
}

class HabitStore extends ChangeNotifier {
  HabitStore() {
    _seed();
  }

  final List<Habit> _habits = [];
  int _nextId = 0;

  List<Habit> get habits => List.unmodifiable(_habits);

  DateTime get today => dateOnly(DateTime.now());

  int get totalHabits => _habits.length;

  int get doneToday => _habits.where((habit) => habit.isDone(today)).length;

  double get progressToday =>
      totalHabits == 0 ? 0 : doneToday / totalHabits;

  bool get allDoneToday => totalHabits > 0 && doneToday == totalHabits;

  List<DateTime> get lastSevenDays {
    final now = today;
    return List<DateTime>.generate(
      7,
      (index) => now.subtract(Duration(days: 6 - index)),
    );
  }

  int completedOn(DateTime day) =>
      _habits.where((habit) => habit.isDone(day)).length;

  int get weeklyCompletions =>
      lastSevenDays.fold(0, (sum, day) => sum + completedOn(day));

  int get bestStreak =>
      _habits.fold(0, (best, habit) => math.max(best, habit.bestStreak()));

  void toggleToday(Habit habit) {
    final key = dayKey(today);
    if (habit.completedDays.contains(key)) {
      habit.completedDays.remove(key);
    } else {
      habit.completedDays.add(key);
    }
    notifyListeners();
  }

  void addHabit(String name, IconData icon) {
    _habits.add(
      Habit(
        id: 'habit-${_nextId++}-${DateTime.now().microsecondsSinceEpoch}',
        name: name,
        icon: icon,
      ),
    );
    notifyListeners();
  }

  ({int index, Habit habit}) removeHabit(Habit habit) {
    final index = _habits.indexOf(habit);
    if (index >= 0) {
      _habits.removeAt(index);
      notifyListeners();
    }
    return (index: index, habit: habit);
  }

  void restoreHabit(int index, Habit habit) {
    final safeIndex = index.clamp(0, _habits.length).toInt();
    _habits.insert(safeIndex, habit);
    notifyListeners();
  }

  void _seed() {
    final now = today;

    Habit build(
      String name,
      IconData icon,
      List<int> daysAgo,
    ) {
      final habit = Habit(id: 'seed-${_nextId++}', name: name, icon: icon);
      for (final offset in daysAgo) {
        habit.completedDays.add(dayKey(now.subtract(Duration(days: offset))));
      }
      return habit;
    }

    _habits.addAll([
      build('Drink 8 glasses of water', Icons.water_drop_outlined,
          const [1, 2, 3, 4, 5]),
      build('Read 10 pages', Icons.menu_book_outlined, const [0, 1, 2, 3, 4]),
      build('Morning walk', Icons.directions_walk, const [1, 2, 3, 4, 5, 6]),
      build('Meditate for 5 minutes', Icons.self_improvement, const [2, 3, 5]),
    ]);
  }
}
