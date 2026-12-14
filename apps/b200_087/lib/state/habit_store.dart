import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({List<Habit>? habits}) : _habits = habits ?? <Habit>[];

  factory HabitStore.seeded() {
    final now = DateTime.now();

    Set<DateTime> daysAgo(List<int> offsets) => {
          for (final offset in offsets)
            DateTime(now.year, now.month, now.day - offset),
        };

    return HabitStore(
      habits: [
        Habit(
          id: 'h1',
          name: 'Drink 8 glasses of water',
          icon: Icons.water_drop,
          completions: daysAgo([0, 1, 2, 3]),
        ),
        Habit(
          id: 'h2',
          name: 'Read 20 minutes',
          icon: Icons.menu_book,
          completions: daysAgo([1, 2]),
        ),
        Habit(
          id: 'h3',
          name: 'Morning stretch',
          icon: Icons.self_improvement,
          completions: daysAgo([0]),
        ),
        Habit(
          id: 'h4',
          name: 'No added sugar',
          icon: Icons.local_cafe,
        ),
      ],
    );
  }

  final List<Habit> _habits;

  List<Habit> get habits => List.unmodifiable(_habits);

  int get total => _habits.length;

  int completedOn(DateTime date) =>
      _habits.where((habit) => habit.isCompletedOn(date)).length;

  bool get isEmpty => _habits.isEmpty;

  void addHabit(String name, IconData icon) {
    _habits.add(
      Habit(
        id: 'h${DateTime.now().microsecondsSinceEpoch}',
        name: name.trim(),
        icon: icon,
      ),
    );
    notifyListeners();
  }

  void toggleHabit(String id, DateTime date) {
    for (final habit in _habits) {
      if (habit.id == id) {
        habit.toggle(date);
        notifyListeners();
        return;
      }
    }
  }

  void removeHabit(String id) {
    _habits.removeWhere((habit) => habit.id == id);
    notifyListeners();
  }

  void restoreHabit(Habit habit, int index) {
    final safeIndex = index.clamp(0, _habits.length);
    _habits.insert(safeIndex, habit);
    notifyListeners();
  }
}
