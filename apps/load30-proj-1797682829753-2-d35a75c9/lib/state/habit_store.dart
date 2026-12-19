import 'package:flutter/foundation.dart';

import '../models/habit.dart';
import '../utils/date_utils.dart';

/// In-memory source of truth for habits and their daily check-ins.
class HabitStore extends ChangeNotifier {
  HabitStore({DateTime? clock}) {
    _seed(clock ?? DateTime.now());
  }

  final List<Habit> _habits = <Habit>[];
  final Map<String, Set<String>> _completions = <String, Set<String>>{};
  int _nextId = 0;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  int get habitCount => _habits.length;

  void _seed(DateTime now) {
    const List<String> names = <String>[
      'Drink water',
      'Morning run',
      'Read 20 minutes',
      'Meditate',
      'Sleep by 11',
    ];
    const List<int> iconIndexes = <int>[0, 1, 2, 3, 4];
    const List<int> colorIndexes = <int>[4, 1, 0, 5, 2];

    for (int index = 0; index < names.length; index++) {
      final habit = Habit(
        id: 'seed-$index',
        name: names[index],
        icon: HabitPalette.icons[iconIndexes[index]],
        colorIndex: colorIndexes[index],
      );
      _habits.add(habit);
      _completions[habit.id] = <String>{};
      for (int back = 1; back <= 13; back++) {
        final day = dateOnly(now).subtract(Duration(days: back));
        if (_seededCompletion(index, back)) {
          _completions[habit.id]!.add(dayKey(day));
        }
      }
    }

    for (final int index in <int>[0, 2, 4]) {
      _completions[_habits[index].id]!.add(dayKey(dateOnly(now)));
    }
  }

  bool _seededCompletion(int habitIndex, int daysAgo) {
    switch (habitIndex) {
      case 0:
        return daysAgo <= 6 || daysAgo % 5 != 0;
      case 1:
        return daysAgo.isOdd;
      case 2:
        return daysAgo <= 5 || daysAgo % 3 == 0;
      case 3:
        return daysAgo % 4 == 0;
      case 4:
        return daysAgo <= 2 || daysAgo % 3 != 1;
      default:
        return false;
    }
  }

  bool isCompleted(Habit habit, DateTime day) =>
      _completions[habit.id]?.contains(dayKey(day)) ?? false;

  int completedCount(DateTime day) =>
      _habits.where((Habit habit) => isCompleted(habit, day)).length;

  double completionRatio(DateTime day) {
    if (_habits.isEmpty) {
      return 0;
    }
    return completedCount(day) / _habits.length;
  }

  /// Toggles today's check-in for [habit]. Returns the new state.
  bool toggle(Habit habit, {DateTime? day}) {
    final target = dateOnly(day ?? DateTime.now());
    final entries = _completions.putIfAbsent(habit.id, () => <String>{});
    final key = dayKey(target);
    final nowDone = !entries.contains(key);
    if (nowDone) {
      entries.add(key);
    } else {
      entries.remove(key);
    }
    notifyListeners();
    return nowDone;
  }

  Habit addHabit({
    required String name,
    required int iconIndex,
    required int colorIndex,
  }) {
    final habit = Habit(
      id: 'habit-${_nextId++}',
      name: name.trim(),
      icon: HabitPalette.icons[iconIndex % HabitPalette.icons.length],
      colorIndex: colorIndex % HabitPalette.colors.length,
    );
    _habits.add(habit);
    _completions[habit.id] = <String>{};
    notifyListeners();
    return habit;
  }

  /// Removes a habit and returns a snapshot so the action can be undone.
  HabitSnapshot deleteHabit(Habit habit) {
    final index = _habits.indexWhere((Habit item) => item.id == habit.id);
    if (index == -1) {
      return HabitSnapshot(
          habit: habit, index: index, completions: const <String>{});
    }
    final completions = Set<String>.of(
      _completions.remove(habit.id) ?? const <String>{},
    );
    _habits.removeAt(index);
    notifyListeners();
    return HabitSnapshot(
      habit: habit,
      index: index,
      completions: completions,
    );
  }

  void restore(HabitSnapshot snapshot) {
    final index = snapshot.index < 0
        ? 0
        : (snapshot.index > _habits.length ? _habits.length : snapshot.index);
    _habits.insert(index, snapshot.habit);
    _completions[snapshot.habit.id] = Set<String>.of(snapshot.completions);
    notifyListeners();
  }

  /// Consecutive completed days ending today, or yesterday when today is open.
  int streakFor(Habit habit, {DateTime? asOf}) {
    var cursor = dateOnly(asOf ?? DateTime.now());
    if (!isCompleted(habit, cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    int count = 0;
    while (isCompleted(habit, cursor)) {
      count++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return count;
  }

  int get bestStreak {
    int best = 0;
    for (final habit in _habits) {
      final streak = streakFor(habit);
      if (streak > best) {
        best = streak;
      }
    }
    return best;
  }

  int get totalCheckIns => _completions.values
      .fold<int>(0, (int sum, Set<String> days) => sum + days.length);

  int checkInsInRange(List<DateTime> days) {
    int total = 0;
    for (final day in days) {
      total += completedCount(day);
    }
    return total;
  }
}

/// A restorable copy of a deleted habit.
class HabitSnapshot {
  const HabitSnapshot({
    required this.habit,
    required this.index,
    required this.completions,
  });

  final Habit habit;
  final int index;
  final Set<String> completions;
}
