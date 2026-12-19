import 'package:flutter/foundation.dart';

import 'dates.dart';
import 'models.dart';

@immutable
class HabitDeletion {
  const HabitDeletion({
    required this.habit,
    required this.index,
    required this.completedDayKeys,
  });

  final Habit habit;
  final int index;
  final List<String> completedDayKeys;
}

class HabitTrackerController extends ChangeNotifier {
  HabitTrackerController({
    DateTime Function()? clock,
    bool seedStarterHabits = true,
  }) : _clock = clock ?? DateTime.now {
    if (seedStarterHabits) {
      _seedStarterHabits();
    }
  }

  final DateTime Function() _clock;
  final List<Habit> _habits = <Habit>[];
  final Map<String, Set<String>> _completions = <String, Set<String>>{};
  int _nextId = 1;

  DateTime get today => dateOnly(_clock());

  bool get hasHabits => _habits.isNotEmpty;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  List<Habit> habitsFor(DateTime date) {
    final day = dateOnly(date);
    return _habits.where((habit) {
      final created = dateOnly(habit.createdAt);
      return !day.isBefore(created) && habit.isScheduledOn(day);
    }).toList(growable: false);
  }

  bool isCompleted(String habitId, DateTime date) =>
      _completions[dayKey(date)]?.contains(habitId) ?? false;

  int completedCountFor(DateTime date) {
    final completedIds = _completions[dayKey(date)];
    if (completedIds == null || completedIds.isEmpty) {
      return 0;
    }
    var count = 0;
    for (final habit in habitsFor(date)) {
      if (completedIds.contains(habit.id)) {
        count++;
      }
    }
    return count;
  }

  void toggleCompletion(String habitId, DateTime date) {
    final ids = _completions.putIfAbsent(dayKey(date), () => <String>{});
    if (!ids.remove(habitId)) {
      ids.add(habitId);
    }
    notifyListeners();
  }

  Habit addHabit(HabitDraft draft) {
    final habit = Habit(
      id: 'habit-${_nextId++}',
      name: draft.name.trim(),
      iconIndex: draft.iconIndex,
      toneIndex: draft.toneIndex,
      weekdays: Set<int>.unmodifiable(draft.weekdays),
      createdAt: today,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void updateHabit(String id, HabitDraft draft) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index < 0) {
      return;
    }
    _habits[index] = _habits[index].copyWith(
      name: draft.name.trim(),
      iconIndex: draft.iconIndex,
      toneIndex: draft.toneIndex,
      weekdays: Set<int>.unmodifiable(draft.weekdays),
    );
    notifyListeners();
  }

  HabitDeletion? removeHabit(String id) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index < 0) {
      return null;
    }
    final habit = _habits.removeAt(index);
    final completedDayKeys = <String>[];
    for (final entry in _completions.entries) {
      if (entry.value.remove(id)) {
        completedDayKeys.add(entry.key);
      }
    }
    notifyListeners();
    return HabitDeletion(
      habit: habit,
      index: index,
      completedDayKeys: completedDayKeys,
    );
  }

  void restoreHabit(HabitDeletion deletion) {
    if (_habits.any((habit) => habit.id == deletion.habit.id)) {
      return;
    }
    var index = deletion.index;
    if (index < 0) {
      index = 0;
    } else if (index > _habits.length) {
      index = _habits.length;
    }
    _habits.insert(index, deletion.habit);
    for (final key in deletion.completedDayKeys) {
      _completions.putIfAbsent(key, () => <String>{}).add(deletion.habit.id);
    }
    notifyListeners();
  }

  int streakFor(Habit habit, {DateTime? asOf}) {
    final currentDay = today;
    final firstDay = dateOnly(habit.createdAt);
    var cursor = dateOnly(asOf ?? currentDay);
    if (cursor.isBefore(firstDay)) {
      return 0;
    }

    // A habit that is still open today should not break a streak built earlier.
    if (isSameDay(cursor, currentDay) &&
        habit.isScheduledOn(cursor) &&
        !isCompleted(habit.id, cursor)) {
      cursor = addDays(cursor, -1);
    }

    var streak = 0;
    var guard = 0;
    while (!cursor.isBefore(firstDay) && guard < 3660) {
      if (habit.isScheduledOn(cursor)) {
        if (isCompleted(habit.id, cursor)) {
          streak++;
        } else {
          break;
        }
      }
      cursor = addDays(cursor, -1);
      guard++;
    }
    return streak;
  }

  void _seedStarterHabits() {
    final base = today;
    final start = addDays(base, -21);
    const Set<int> everyDay = <int>{1, 2, 3, 4, 5, 6, 7};

    _habits.addAll(<Habit>[
      Habit(
        id: 'habit-${_nextId++}',
        name: 'Morning stretch',
        iconIndex: 3,
        toneIndex: 0,
        weekdays: everyDay,
        createdAt: start,
      ),
      Habit(
        id: 'habit-${_nextId++}',
        name: 'Read 10 pages',
        iconIndex: 1,
        toneIndex: 1,
        weekdays: everyDay,
        createdAt: start,
      ),
      Habit(
        id: 'habit-${_nextId++}',
        name: 'Drink 8 glasses of water',
        iconIndex: 2,
        toneIndex: 3,
        weekdays: everyDay,
        createdAt: start,
      ),
      Habit(
        id: 'habit-${_nextId++}',
        name: 'Journal before bed',
        iconIndex: 5,
        toneIndex: 4,
        weekdays: everyDay,
        createdAt: start,
      ),
    ]);

    // Deterministic sample history, expressed as days before today.
    const Map<String, List<int>> history = <String, List<int>>{
      'habit-1': <int>[1, 2, 4, 5],
      'habit-2': <int>[0, 1, 2, 3, 4, 5, 6],
      'habit-3': <int>[0, 1, 3, 4, 5, 6],
      'habit-4': <int>[2, 4],
    };
    history.forEach((habitId, daysAgo) {
      for (final offset in daysAgo) {
        final key = dayKey(addDays(base, -offset));
        _completions.putIfAbsent(key, () => <String>{}).add(habitId);
      }
    });
  }
}
