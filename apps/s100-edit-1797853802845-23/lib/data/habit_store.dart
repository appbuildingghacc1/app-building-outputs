import 'package:flutter/widgets.dart';

import '../models/habit.dart';
import '../utils/dates.dart';

class HabitStore extends ChangeNotifier {
  HabitStore.seeded() {
    final now = dateOnly(DateTime.now());
    DateTime daysAgo(int days) => DateTime(now.year, now.month, now.day - days);
    _habits.addAll(<Habit>[
      Habit(
        id: 'h1',
        name: 'Drink 8 glasses of water',
        emoji: '💧',
        colorIndex: 1,
        completedDates: <String>{
          dateKey(now),
          dateKey(daysAgo(1)),
          dateKey(daysAgo(2)),
          dateKey(daysAgo(4)),
        },
      ),
      Habit(
        id: 'h2',
        name: 'Move for 20 minutes',
        emoji: '🏃',
        colorIndex: 0,
        completedDates: <String>{
          dateKey(daysAgo(1)),
          dateKey(daysAgo(2)),
          dateKey(daysAgo(3)),
        },
      ),
      Habit(
        id: 'h3',
        name: 'Read 10 pages',
        emoji: '📖',
        colorIndex: 2,
        completedDates: <String>{
          dateKey(daysAgo(1)),
          dateKey(daysAgo(3)),
          dateKey(daysAgo(5)),
        },
      ),
      Habit(
        id: 'h4',
        name: 'Evening wind-down',
        emoji: '🌙',
        colorIndex: 5,
        completedDates: <String>{dateKey(now)},
      ),
    ]);
  }

  final List<Habit> _habits = <Habit>[];

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  Habit? byId(String id) {
    for (final habit in _habits) {
      if (habit.id == id) {
        return habit;
      }
    }
    return null;
  }

  void toggle(Habit habit, DateTime date) {
    final key = dateKey(date);
    if (!habit.completedDates.remove(key)) {
      habit.completedDates.add(key);
    }
    notifyListeners();
  }

  void add({
    required String name,
    required String emoji,
    required int colorIndex,
  }) {
    _habits.add(
      Habit(
        id: 'h${DateTime.now().microsecondsSinceEpoch}',
        name: name.trim(),
        emoji: emoji,
        colorIndex: colorIndex,
      ),
    );
    notifyListeners();
  }

  void update(
    Habit habit, {
    required String name,
    required String emoji,
    required int colorIndex,
  }) {
    habit
      ..name = name.trim()
      ..emoji = emoji
      ..colorIndex = colorIndex;
    notifyListeners();
  }

  void remove(Habit habit) {
    _habits.remove(habit);
    notifyListeners();
  }

  int doneCount(DateTime date) =>
      _habits.where((habit) => habit.isDoneOn(date)).length;

  double progress(DateTime date) =>
      _habits.isEmpty ? 0 : doneCount(date) / _habits.length;

  int get totalCompletions =>
      _habits.fold<int>(0, (sum, habit) => sum + habit.totalCompletions);

  int bestCurrentStreak(DateTime today) => _habits.fold<int>(0, (best, habit) {
        final streak = habit.currentStreak(today);
        return streak > best ? streak : best;
      });

  int bestEverStreak() => _habits.fold<int>(0, (best, habit) {
        final streak = habit.bestStreak();
        return streak > best ? streak : best;
      });

  List<DayProgress> lastSevenDays(DateTime today) {
    final base = dateOnly(today);
    return <DayProgress>[
      for (var i = 6; i >= 0; i--)
        DayProgress(
          day: DateTime(base.year, base.month, base.day - i),
          done: doneCount(DateTime(base.year, base.month, base.day - i)),
          total: _habits.length,
        ),
    ];
  }
}

class HabitScope extends InheritedNotifier<HabitStore> {
  const HabitScope({
    super.key,
    required HabitStore store,
    required super.child,
  }) : super(notifier: store);

  static HabitStore of(BuildContext context) {
    final HabitScope? scope =
        context.dependOnInheritedWidgetOfExactType<HabitScope>();
    assert(scope != null, 'HabitScope was not found in the widget tree.');
    return scope!.notifier!;
  }

  /// Non-listening lookup for use inside callbacks.
  static HabitStore read(BuildContext context) {
    final HabitScope? scope = context.getInheritedWidgetOfExactType<HabitScope>();
    assert(scope != null, 'HabitScope was not found in the widget tree.');
    return scope!.notifier!;
  }
}
