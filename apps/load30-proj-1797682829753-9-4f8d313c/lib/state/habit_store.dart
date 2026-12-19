import 'package:flutter/foundation.dart';

import '../models/habit.dart';
import '../utils/dates.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({List<Habit>? habits}) : _habits = habits ?? <Habit>[];

  factory HabitStore.seeded() {
    final DateTime today = dateOnly(DateTime.now());
    Habit build(String id, String name, String emoji, List<int> offsets) {
      return Habit(
        id: id,
        name: name,
        emoji: emoji,
        createdAt: DateTime(today.year, today.month, today.day - 30),
        completedDays: offsets
            .map((int offset) =>
                DateTime(today.year, today.month, today.day - offset))
            .toSet(),
      );
    }

    return HabitStore(
      habits: <Habit>[
        build('water', 'Drink water', '💧', <int>[0, 1, 2, 3, 4]),
        build('read', 'Read 10 pages', '📚', <int>[1, 2, 3, 5]),
        build('walk', 'Morning walk', '🏃', <int>[0, 1, 2, 3, 4, 5, 6]),
      ],
    );
  }

  final List<Habit> _habits;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  int get doneToday {
    final DateTime today = DateTime.now();
    return _habits.where((Habit habit) => habit.isDoneOn(today)).length;
  }

  Habit? habitById(String id) {
    for (final Habit habit in _habits) {
      if (habit.id == id) {
        return habit;
      }
    }
    return null;
  }

  void addHabit({required String name, required String emoji}) {
    final DateTime now = DateTime.now();
    _habits.add(
      Habit(
        id: '${now.microsecondsSinceEpoch}',
        name: name,
        emoji: emoji,
        createdAt: now,
      ),
    );
    notifyListeners();
  }

  Habit? removeHabit(String id) {
    final int index = _habits.indexWhere((Habit habit) => habit.id == id);
    if (index < 0) {
      return null;
    }
    final Habit removed = _habits.removeAt(index);
    notifyListeners();
    return removed;
  }

  void restoreHabit(Habit habit) {
    if (_habits.any((Habit item) => item.id == habit.id)) {
      return;
    }
    _habits.add(habit);
    notifyListeners();
  }

  void toggleHabit(String id, DateTime date) {
    final Habit? habit = habitById(id);
    if (habit == null) {
      return;
    }
    habit.toggle(date);
    notifyListeners();
  }
}
