import 'package:flutter/foundation.dart';

import 'habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore.seeded() {
    final now = DateTime.now();
    _habits
      ..add(
        Habit(id: 'h-water', name: 'Drink 8 glasses of water', emoji: '💧')
          ..completedDays.addAll(<String>[
            _offsetKey(now, 1),
            _offsetKey(now, 2),
            _offsetKey(now, 3),
          ]),
      )
      ..add(
        Habit(id: 'h-read', name: 'Read 10 pages', emoji: '📚')
          ..completedDays.addAll(<String>[
            _offsetKey(now, 1),
            _offsetKey(now, 2),
          ]),
      )
      ..add(
        Habit(id: 'h-move', name: 'Move for 20 minutes', emoji: '🏃'),
      )
      ..add(
        Habit(id: 'h-meditate', name: 'Meditate', emoji: '🧘')
          ..completedDays.add(_offsetKey(now, 0)),
      );
  }

  final List<Habit> _habits = <Habit>[];

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  int get totalHabits => _habits.length;

  int get doneToday {
    final now = DateTime.now();
    return _habits.where((habit) => habit.isDone(now)).length;
  }

  double get todayProgress =>
      _habits.isEmpty ? 0 : doneToday / _habits.length;

  void toggleToday(Habit habit) => toggleDay(habit, DateTime.now());

  void toggleDay(Habit habit, DateTime day) {
    if (!_habits.contains(habit)) return;
    habit.toggle(day);
    notifyListeners();
  }

  void addHabit(String name, String emoji) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _habits.add(
      Habit(
        id: 'h-${DateTime.now().microsecondsSinceEpoch}',
        name: trimmed,
        emoji: emoji,
      ),
    );
    notifyListeners();
  }

  void deleteHabit(Habit habit) {
    _habits.remove(habit);
    notifyListeners();
  }

  static String _offsetKey(DateTime base, int daysAgo) =>
      Habit.dayKey(DateTime(base.year, base.month, base.day - daysAgo));
}
