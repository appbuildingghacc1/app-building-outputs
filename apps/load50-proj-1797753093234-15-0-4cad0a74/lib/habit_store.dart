import 'package:flutter/foundation.dart';

import 'models.dart';

class HabitStore extends ChangeNotifier {
  HabitStore() {
    _seed();
  }

  final List<Habit> _habits = [];
  int _nextId = 1;

  DateTime get today => dateOnly(DateTime.now());

  List<Habit> get habits => List.unmodifiable(_habits);

  int get totalToday => _habits.length;

  int get completedToday =>
      _habits.where((habit) => isDone(habit, today)).length;

  double get todayProgress => totalToday == 0 ? 0 : completedToday / totalToday;

  int get weeklyDone {
    var total = 0;
    for (final habit in _habits) {
      total += doneInLastSeven(habit);
    }
    return total;
  }

  int get weeklyGoal => _habits.length * 7;

  double get weeklyProgress => weeklyGoal == 0 ? 0 : weeklyDone / weeklyGoal;

  int get bestStreak {
    var best = 0;
    for (final habit in _habits) {
      final streak = currentStreak(habit);
      if (streak > best) best = streak;
    }
    return best;
  }

  DateTime dayAt(int daysAgo) =>
      DateTime(today.year, today.month, today.day - daysAgo);

  bool isDone(Habit habit, DateTime day) =>
      habit.completedOn.contains(dayKey(day));

  void toggleToday(Habit habit) {
    final key = dayKey(today);
    if (!habit.completedOn.remove(key)) {
      habit.completedOn.add(key);
    }
    notifyListeners();
  }

  Habit addHabit({
    required String name,
    required String emoji,
    required int colorValue,
  }) {
    final trimmed = name.trim();
    final habit = Habit(
      id: 'habit_${_nextId++}',
      name: trimmed.isEmpty ? 'New habit' : trimmed,
      emoji: emoji,
      colorValue: colorValue,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void deleteHabit(String id) {
    _habits.removeWhere((habit) => habit.id == id);
    notifyListeners();
  }

  void restoreSamples() {
    _seed();
    notifyListeners();
  }

  int currentStreak(Habit habit) {
    var offset = isDone(habit, today) ? 0 : 1;
    var streak = 0;
    while (isDone(habit, dayAt(offset))) {
      streak++;
      offset++;
    }
    return streak;
  }

  int doneInLastSeven(Habit habit) {
    var done = 0;
    for (var offset = 0; offset < 7; offset++) {
      if (isDone(habit, dayAt(offset))) done++;
    }
    return done;
  }

  List<DaySummary> lastSevenDays() {
    return List.generate(7, (index) {
      final daysAgo = 6 - index;
      final day = dayAt(daysAgo);
      final completed = _habits.where((habit) => isDone(habit, day)).length;
      return DaySummary(
        date: day,
        completed: completed,
        total: _habits.length,
        isToday: daysAgo == 0,
      );
    });
  }

  Set<String> _keysFor(Set<int> daysAgo) =>
      daysAgo.map((offset) => dayKey(dayAt(offset))).toSet();

  void _seed() {
    _habits
      ..clear()
      ..addAll([
        Habit(
          id: 'water',
          name: 'Drink water',
          emoji: '💧',
          colorValue: 0xFF2F7D62,
          completedOn: _keysFor({0, 1, 2, 3, 4, 5, 6}),
        ),
        Habit(
          id: 'read',
          name: 'Read 10 pages',
          emoji: '📖',
          colorValue: 0xFF2563EB,
          completedOn: _keysFor({1, 2, 3, 5}),
        ),
        Habit(
          id: 'walk',
          name: 'Walk 20 minutes',
          emoji: '🚶',
          colorValue: 0xFFB45309,
          completedOn: _keysFor({0, 1, 3, 4}),
        ),
        Habit(
          id: 'meditate',
          name: 'Meditate',
          emoji: '🧘',
          colorValue: 0xFF7C3AED,
          completedOn: _keysFor({1, 2, 6}),
        ),
      ]);
    _nextId = 5;
  }
}
