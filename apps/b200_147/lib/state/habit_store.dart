import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore() {
    _seed();
  }

  final List<Habit> _habits = <Habit>[];

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  DateTime get today => dateOnly(DateTime.now());

  int get totalHabits => _habits.length;

  int get completedToday => _habits.where((habit) => habit.isDone(today)).length;

  double get todayProgress =>
      _habits.isEmpty ? 0 : completedToday / _habits.length;

  int get checkInsLastSevenDays => _habits.fold(
        0,
        (total, habit) =>
            total + habit.completionsInLastDays(today, 7),
      );

  bool isDoneToday(Habit habit) => habit.isDone(today);

  void toggleToday(Habit habit) {
    habit.toggle(today);
    notifyListeners();
  }

  Habit addHabit({
    required String name,
    required IconData icon,
    required Color color,
  }) {
    final habit = Habit(
      id: 'habit-${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim(),
      icon: icon,
      color: color,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  Habit removeHabit(String id) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    final habit = _habits.removeAt(index);
    notifyListeners();
    return habit;
  }

  void restoreHabit(Habit habit, {int? index}) {
    var target = index ?? _habits.length;
    if (target < 0) target = 0;
    if (target > _habits.length) target = _habits.length;
    _habits.insert(target, habit);
    notifyListeners();
  }

  void _seed() {
    final current = today;

    Habit seeded(
      String id,
      String name,
      IconData icon,
      Color color,
      List<int> daysAgo,
    ) {
      return Habit(
        id: id,
        name: name,
        icon: icon,
        color: color,
        completedDates: {
          for (final offset in daysAgo)
            Habit.dateKey(addDays(current, -offset)),
        },
      );
    }

    _habits.addAll(<Habit>[
      seeded('read', 'Read 20 pages', Icons.menu_book_rounded,
          const Color(0xFF5B5BD6), <int>[0, 1, 2, 4, 5]),
      seeded('water', 'Drink 8 glasses of water', Icons.water_drop_rounded,
          const Color(0xFF0284C7), <int>[0, 1, 3]),
      seeded('move', 'Move for 30 minutes', Icons.directions_run_rounded,
          const Color(0xFF16A34A), <int>[0, 2, 3, 4]),
      seeded('reflect', 'Evening reflection', Icons.self_improvement_rounded,
          const Color(0xFFD97706), <int>[1, 2]),
    ]);
  }
}
