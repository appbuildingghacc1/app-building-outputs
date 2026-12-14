import 'package:flutter/foundation.dart';

import 'habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore() {
    _seed();
  }

  final List<Habit> _habits = <Habit>[];
  int _nextId = 1;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  int get total => _habits.length;

  int get completedToday =>
      _habits.where((Habit habit) => habit.isCompletedToday).length;

  double get progress => total == 0 ? 0 : completedToday / total;

  bool get allDone => total > 0 && completedToday == total;

  void _seed() {
    _habits.addAll(<Habit>[
      Habit(id: _nextId++, name: 'Drink 8 glasses of water', emoji: '💧'),
      Habit(id: _nextId++, name: 'Read for 20 minutes', emoji: '📚'),
      Habit(id: _nextId++, name: 'Move your body for 30 minutes', emoji: '🏃'),
      Habit(id: _nextId++, name: 'Meditate for 10 minutes', emoji: '🧘'),
    ]);
  }

  void toggleToday(int id) {
    final int index = _habits.indexWhere((Habit habit) => habit.id == id);
    if (index == -1) return;
    final Habit habit = _habits[index];
    final String key = dayKey(DateTime.now());
    if (!habit.completedDays.add(key)) {
      habit.completedDays.remove(key);
    }
    notifyListeners();
  }

  void addHabit({required String name, required String emoji}) {
    final String trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _habits.add(Habit(id: _nextId++, name: trimmed, emoji: emoji));
    notifyListeners();
  }

  void removeHabit(int id) {
    final int before = _habits.length;
    _habits.removeWhere((Habit habit) => habit.id == id);
    if (_habits.length != before) {
      notifyListeners();
    }
  }

  int streakFor(Habit habit) {
    final DateTime now = DateTime.now();
    DateTime cursor = DateTime(now.year, now.month, now.day);
    if (!habit.isCompletedOn(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    int streak = 0;
    while (habit.isCompletedOn(cursor)) {
      streak += 1;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }
}
