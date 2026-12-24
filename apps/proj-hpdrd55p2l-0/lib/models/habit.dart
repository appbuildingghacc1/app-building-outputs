import 'package:flutter/material.dart';

/// Tonal accent palette used for individual habits. Each color has a light
/// and a dark variant so it stays readable on both themes.
class HabitPalette {
  const HabitPalette._();

  static const List<Color> light = [
    Color(0xFF2E7D5B),
    Color(0xFF1F6FB2),
    Color(0xFFB4621A),
    Color(0xFF6B4BB8),
    Color(0xFFB03A6B),
    Color(0xFF00796B),
  ];

  static const List<Color> dark = [
    Color(0xFF7FD6A8),
    Color(0xFF8FC4F5),
    Color(0xFFF2B27A),
    Color(0xFFC3B0F0),
    Color(0xFFF2A0BD),
    Color(0xFF6FD3C7),
  ];

  static int get length => light.length;

  static Color of(int index, Brightness brightness) {
    final colors = brightness == Brightness.dark ? dark : light;
    return colors[index % colors.length];
  }

  /// Text/icon color that sits on top of [accent].
  static Color onAccent(Color accent) {
    return ThemeData.estimateBrightnessForColor(accent) == Brightness.dark
        ? Colors.white
        : const Color(0xFF14241C);
  }
}

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.colorIndex,
    Set<String>? doneDays,
  }) : doneDays = doneDays ?? <String>{};

  final String id;
  String name;
  String emoji;
  int colorIndex;
  final Set<String> doneDays;

  static DateTime dateOnly(DateTime day) =>
      DateTime.utc(day.year, day.month, day.day);

  static String dayKey(DateTime day) {
    final d = day.isUtc ? day : dateOnly(day);
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final dd = d.day.toString().padLeft(2, '0');
    return '$y-$m-$dd';
  }

  static DateTime? parseKey(String key) {
    final parts = key.split('-');
    if (parts.length != 3) return null;
    final y = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final d = int.tryParse(parts[2]);
    if (y == null || m == null || d == null) return null;
    return DateTime.utc(y, m, d);
  }

  bool isDone(DateTime day) => doneDays.contains(dayKey(day));

  void toggle(DateTime day) {
    final key = dayKey(day);
    if (!doneDays.remove(key)) doneDays.add(key);
  }

  /// Consecutive completed days ending today, or yesterday if today is not
  /// done yet.
  int streak(DateTime today) {
    var cursor = dateOnly(today);
    if (!isDone(cursor)) cursor = cursor.subtract(const Duration(days: 1));
    var count = 0;
    while (isDone(cursor)) {
      count++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return count;
  }

  int completionsLast7(DateTime today) {
    final base = dateOnly(today);
    var count = 0;
    for (var i = 0; i < 7; i++) {
      if (isDone(base.subtract(Duration(days: i)))) count++;
    }
    return count;
  }

  /// Longest run of consecutive completed days recorded in [doneDays].
  int bestStreak() {
    if (doneDays.isEmpty) return 0;
    final dates = <DateTime>[];
    for (final key in doneDays) {
      final parsed = parseKey(key);
      if (parsed != null) dates.add(parsed);
    }
    if (dates.isEmpty) return 0;
    dates.sort();
    var best = 1;
    var run = 1;
    for (var i = 1; i < dates.length; i++) {
      final diff = dates[i].difference(dates[i - 1]).inDays;
      if (diff == 1) {
        run++;
        if (run > best) best = run;
      } else if (diff != 0) {
        run = 1;
      }
    }
    return best;
  }
}

class HabitStore extends ChangeNotifier {
  HabitStore() : _habits = [];

  HabitStore.seeded() : _habits = _buildSeed();

  final List<Habit> _habits;
  int _idCounter = 0;

  List<Habit> get habits => List.unmodifiable(_habits);

  DateTime get today => Habit.dateOnly(DateTime.now());

  int get total => _habits.length;

  int get doneToday => _habits.where((h) => h.isDone(today)).length;

  int get remainingToday => total - doneToday;

  int get bestStreak {
    var best = 0;
    for (final h in _habits) {
      final current = h.streak(today);
      final allTime = h.bestStreak();
      final value = current > allTime ? current : allTime;
      if (value > best) best = value;
    }
    return best;
  }

  int get completionsThisWeek {
    final t = today;
    var sum = 0;
    for (final h in _habits) {
      sum += h.completionsLast7(t);
    }
    return sum;
  }

  int get maxWeeklyCompletions => _habits.length * 7;

  int completionsOn(DateTime day) =>
      _habits.where((h) => h.isDone(day)).length;

  void toggleHabit(Habit habit, [DateTime? day]) {
    habit.toggle(day ?? today);
    notifyListeners();
  }

  void addHabit({
    required String name,
    required String emoji,
    required int colorIndex,
  }) {
    _idCounter++;
    _habits.add(
      Habit(
        id: 'habit-${DateTime.now().microsecondsSinceEpoch}-$_idCounter',
        name: name.trim(),
        emoji: emoji,
        colorIndex: colorIndex,
      ),
    );
    notifyListeners();
  }

  void updateHabit(
    Habit habit, {
    required String name,
    required String emoji,
    required int colorIndex,
  }) {
    habit.name = name.trim();
    habit.emoji = emoji;
    habit.colorIndex = colorIndex;
    notifyListeners();
  }

  void removeHabit(Habit habit) {
    _habits.remove(habit);
    notifyListeners();
  }

  static List<Habit> _buildSeed() {
    final now = DateTime.now();
    final base = DateTime.utc(now.year, now.month, now.day);

    Set<String> pastDays(List<int> offsets) => {
          for (final o in offsets)
            Habit.dayKey(base.subtract(Duration(days: o))),
        };

    return [
      Habit(
        id: 'seed-water',
        name: 'شرب 8 أكواب ماء',
        emoji: '💧',
        colorIndex: 1,
        doneDays: pastDays([1, 2, 3, 5]),
      ),
      Habit(
        id: 'seed-read',
        name: 'قراءة 20 صفحة',
        emoji: '📖',
        colorIndex: 3,
        doneDays: pastDays([1, 2, 4]),
      ),
      Habit(
        id: 'seed-walk',
        name: 'المشي 20 دقيقة',
        emoji: '🚶',
        colorIndex: 0,
        doneDays: pastDays([1, 3, 6]),
      ),
    ];
  }
}
