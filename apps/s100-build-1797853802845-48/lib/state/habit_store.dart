import 'package:flutter/widgets.dart';

import '../models/habit.dart';
import '../utils/date_helpers.dart';

class HabitStore extends ChangeNotifier {
  HabitStore() {
    _seed();
  }

  final List<Habit> _habits = <Habit>[];
  final Map<String, Set<int>> _completions = <String, Set<int>>{};
  int _nextId = 1;

  DateTime get today => dateOnly(DateTime.now());

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get hasHabits => _habits.isNotEmpty;

  Habit? habitById(String id) {
    for (final Habit habit in _habits) {
      if (habit.id == id) {
        return habit;
      }
    }
    return null;
  }

  bool isDone(String habitId, DateTime day) {
    return _completions[habitId]?.contains(dateKey(dateOnly(day))) ?? false;
  }

  int doneCount(DateTime day) {
    final int key = dateKey(dateOnly(day));
    int count = 0;
    for (final Habit habit in _habits) {
      if (_completions[habit.id]?.contains(key) ?? false) {
        count++;
      }
    }
    return count;
  }

  double completionRate(DateTime day) {
    if (_habits.isEmpty) {
      return 0;
    }
    return doneCount(day) / _habits.length;
  }

  void toggle(String habitId, [DateTime? day]) {
    final DateTime target = dateOnly(day ?? today);
    final int key = dateKey(target);
    final Set<int> done = _completions.putIfAbsent(habitId, () => <int>{});
    if (!done.remove(key)) {
      done.add(key);
    }
    notifyListeners();
  }

  void addHabit(String title, String emoji) {
    final String cleanTitle = title.trim();
    if (cleanTitle.isEmpty) {
      return;
    }
    final Habit habit = Habit(
      id: 'habit_${_nextId++}',
      title: cleanTitle,
      emoji: emoji,
    );
    _habits.add(habit);
    _completions[habit.id] = <int>{};
    notifyListeners();
  }

  void updateHabit(String id, {String? title, String? emoji}) {
    final int index = _habits.indexWhere((Habit habit) => habit.id == id);
    if (index == -1) {
      return;
    }
    final String cleanTitle = (title ?? _habits[index].title).trim();
    if (cleanTitle.isEmpty) {
      return;
    }
    _habits[index] = _habits[index].copyWith(
      title: cleanTitle,
      emoji: emoji,
    );
    notifyListeners();
  }

  void deleteHabit(String id) {
    _habits.removeWhere((Habit habit) => habit.id == id);
    _completions.remove(id);
    notifyListeners();
  }

  int currentStreak(Habit habit) {
    DateTime cursor = today;
    if (!isDone(habit.id, cursor)) {
      cursor = addDays(cursor, -1);
    }
    int streak = 0;
    while (isDone(habit.id, cursor)) {
      streak++;
      cursor = addDays(cursor, -1);
    }
    return streak;
  }

  int completionsInLastSevenDays(Habit habit) {
    int total = 0;
    for (final DateTime day in lastSevenDays(today)) {
      if (isDone(habit.id, day)) {
        total++;
      }
    }
    return total;
  }

  int get weeklyCheckIns {
    int total = 0;
    for (final Habit habit in _habits) {
      total += completionsInLastSevenDays(habit);
    }
    return total;
  }

  double get weeklyRate {
    if (_habits.isEmpty) {
      return 0;
    }
    return weeklyCheckIns / (_habits.length * 7);
  }

  int get longestActiveStreak {
    int best = 0;
    for (final Habit habit in _habits) {
      final int streak = currentStreak(habit);
      if (streak > best) {
        best = streak;
      }
    }
    return best;
  }

  void _seed() {
    final List<Habit> starterHabits = <Habit>[
      Habit(id: 'habit_${_nextId++}', title: 'Drink a glass of water', emoji: '💧'),
      Habit(id: 'habit_${_nextId++}', title: 'Read 20 minutes', emoji: '📖'),
      Habit(id: 'habit_${_nextId++}', title: 'Move your body', emoji: '🏃'),
      Habit(id: 'habit_${_nextId++}', title: 'Breathe and reset', emoji: '🧘'),
      Habit(id: 'habit_${_nextId++}', title: 'Lights out by 11', emoji: '🌙'),
    ];
    _habits.addAll(starterHabits);

    final DateTime base = today;
    for (int index = 0; index < starterHabits.length; index++) {
      final Set<int> done = <int>{};
      for (int offset = 1; offset <= 24; offset++) {
        if ((offset * 2 + index * 3) % 5 != 0) {
          done.add(dateKey(addDays(base, -offset)));
        }
      }
      _completions[starterHabits[index].id] = done;
    }

    for (int index = 0; index < 2; index++) {
      _completions[starterHabits[index * 2].id]!.add(dateKey(base));
    }
  }
}

class HabitScope extends InheritedNotifier<HabitStore> {
  const HabitScope({
    super.key,
    required HabitStore super.notifier,
    required super.child,
  });

  static HabitStore of(BuildContext context) {
    final HabitScope? scope =
        context.dependOnInheritedWidgetOfExactType<HabitScope>();
    assert(scope != null, 'HabitScope is missing above this widget.');
    return scope!.notifier!;
  }

  static HabitStore read(BuildContext context) {
    final HabitScope? scope =
        context.getInheritedWidgetOfExactType<HabitScope>();
    assert(scope != null, 'HabitScope is missing above this widget.');
    return scope!.notifier!;
  }
}
