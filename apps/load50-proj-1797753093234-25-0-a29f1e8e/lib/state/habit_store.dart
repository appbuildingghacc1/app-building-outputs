import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore() {
    _seed();
  }

  static const List<Color> palette = <Color>[
    Color(0xFF2F6B54),
    Color(0xFF3F6596),
    Color(0xFF8A5A3C),
    Color(0xFF71548F),
    Color(0xFF9A7328),
    Color(0xFF9C4F63),
  ];

  static const List<String> emojis = <String>[
    '💧',
    '📚',
    '🏃',
    '🧘',
    '🌙',
    '🥗',
    '✍️',
    '🎯',
  ];

  final List<Habit> _habits = <Habit>[];

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  DateTime get today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  int get totalHabits => _habits.length;

  int get doneToday => _habits.where((h) => h.isDone(today)).length;

  double get todayProgress =>
      _habits.isEmpty ? 0 : doneToday / _habits.length;

  int get bestStreak {
    var best = 0;
    for (final habit in _habits) {
      final streak = habit.currentStreak(today);
      if (streak > best) best = streak;
    }
    return best;
  }

  int completionsOn(DateTime date) =>
      _habits.where((h) => h.isDone(date)).length;

  List<int> get weekCounts {
    final t = today;
    return List<int>.generate(7, (i) {
      final date = DateTime(t.year, t.month, t.day - (6 - i));
      return completionsOn(date);
    });
  }

  int get weekTotal => weekCounts.fold<int>(0, (sum, value) => sum + value);

  bool isDoneToday(Habit habit) => habit.isDone(today);

  void toggleToday(Habit habit) {
    habit.setDone(today, !habit.isDone(today));
    notifyListeners();
  }

  void toggleDay(Habit habit, DateTime date) {
    habit.setDone(date, !habit.isDone(date));
    notifyListeners();
  }

  void addHabit({
    required String name,
    required String emoji,
    required Color color,
  }) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _habits.add(
      Habit(
        id: 'h${DateTime.now().microsecondsSinceEpoch}',
        name: trimmed,
        emoji: emoji,
        color: color,
        createdAt: today,
      ),
    );
    notifyListeners();
  }

  void removeHabit(String id) {
    _habits.removeWhere((h) => h.id == id);
    notifyListeners();
  }

  void _seed() {
    final t = today;

    Habit build(
      String id,
      String name,
      String emoji,
      Color color,
      int ageInDays,
      List<int> doneDaysAgo,
    ) {
      final habit = Habit(
        id: id,
        name: name,
        emoji: emoji,
        color: color,
        createdAt: DateTime(t.year, t.month, t.day - ageInDays),
      );
      for (final offset in doneDaysAgo) {
        habit.setDone(DateTime(t.year, t.month, t.day - offset), true);
      }
      return habit;
    }

    _habits.addAll(<Habit>[
      build('water', 'Drink water', '💧', palette[0], 42,
          <int>[0, 1, 2, 3, 4, 5, 6, 7, 8, 9]),
      build('read', 'Read 10 pages', '📚', palette[1], 30,
          <int>[0, 1, 2, 4, 5, 6]),
      build('move', 'Move your body', '🏃', palette[2], 21,
          <int>[0, 1, 3, 5]),
      build('reflect', 'Evening reflection', '✍️', palette[3], 14,
          <int>[1, 2, 4]),
    ]);
  }
}
