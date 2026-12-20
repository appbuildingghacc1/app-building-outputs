import 'package:flutter/foundation.dart';

import 'models.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({
    DateTime Function()? clock,
    bool seedStarterHabits = true,
  }) : _clock = clock ?? DateTime.now {
    if (seedStarterHabits) {
      _addStarterHabits();
    }
  }

  final DateTime Function() _clock;
  final List<Habit> _habits = <Habit>[];
  final Map<String, Set<String>> _completions = <String, Set<String>>{};
  int _nextId = 1;

  DateTime get today => dateOnly(_clock());

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  void _addStarterHabits() {
    final start = today;
    _habits.addAll(<Habit>[
      Habit(
        id: _newId(),
        name: 'Drink 8 glasses of water',
        glyph: HabitGlyph.water,
        accentIndex: 4,
        createdOn: start,
      ),
      Habit(
        id: _newId(),
        name: 'Move for 20 minutes',
        glyph: HabitGlyph.move,
        accentIndex: 1,
        createdOn: start,
      ),
      Habit(
        id: _newId(),
        name: 'Read 10 pages',
        glyph: HabitGlyph.read,
        accentIndex: 2,
        createdOn: start,
      ),
    ]);
  }

  String _newId() => 'habit-${_nextId++}';

  Habit? habitById(String id) {
    for (final habit in _habits) {
      if (habit.id == id) return habit;
    }
    return null;
  }

  bool isDone(String habitId, DateTime day) =>
      _completions[habitId]?.contains(dayKey(day)) ?? false;

  bool toggle(String habitId, DateTime day) {
    if (habitById(habitId) == null) return false;
    final key = dayKey(day);
    final days = _completions.putIfAbsent(habitId, () => <String>{});
    final bool nowDone;
    if (days.remove(key)) {
      nowDone = false;
    } else {
      days.add(key);
      nowDone = true;
    }
    notifyListeners();
    return nowDone;
  }

  Habit addHabit(HabitDraft draft) {
    final habit = Habit(
      id: _newId(),
      name: draft.name.trim(),
      glyph: draft.glyph,
      accentIndex: draft.accentIndex % habitAccents.length,
      createdOn: today,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void updateHabit(String id, HabitDraft draft) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1) return;
    _habits[index] = _habits[index].copyWith(
      name: draft.name.trim(),
      glyph: draft.glyph,
      accentIndex: draft.accentIndex % habitAccents.length,
    );
    notifyListeners();
  }

  HabitRemoval? removeHabit(String id) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1) return null;
    final habit = _habits.removeAt(index);
    final completedDays = _completions.remove(id) ?? <String>{};
    notifyListeners();
    return HabitRemoval(
      habit: habit,
      index: index,
      completedDays: completedDays,
    );
  }

  void restore(HabitRemoval removal) {
    if (habitById(removal.habit.id) != null) return;
    final index = removal.index.clamp(0, _habits.length);
    _habits.insert(index, removal.habit);
    if (removal.completedDays.isNotEmpty) {
      _completions[removal.habit.id] = Set<String>.of(removal.completedDays);
    }
    notifyListeners();
  }

  int completedOn(DateTime day) {
    var count = 0;
    for (final habit in _habits) {
      if (isDone(habit.id, day)) count++;
    }
    return count;
  }

  int currentStreak(String habitId) {
    final days = _completions[habitId];
    if (days == null || days.isEmpty) return 0;
    var cursor = today;
    if (!days.contains(dayKey(cursor))) {
      cursor = addDays(cursor, -1);
    }
    var streak = 0;
    while (days.contains(dayKey(cursor))) {
      streak++;
      cursor = addDays(cursor, -1);
    }
    return streak;
  }

  int longestStreak(String habitId) {
    final days = _completions[habitId];
    if (days == null || days.isEmpty) return 0;
    final sorted = days.map(_parseKey).whereType<DateTime>().toList()..sort();
    var best = 1;
    var run = 1;
    for (var i = 1; i < sorted.length; i++) {
      final isNextDay = dayKey(addDays(sorted[i - 1], 1)) == dayKey(sorted[i]);
      if (isNextDay) {
        run++;
        if (run > best) best = run;
      } else {
        run = 1;
      }
    }
    return best;
  }

  DateTime? _parseKey(String key) {
    final parts = key.split('-');
    if (parts.length != 3) return null;
    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final day = int.tryParse(parts[2]);
    if (year == null || month == null || day == null) return null;
    return DateTime(year, month, day);
  }

  int get bestStreak {
    var best = 0;
    for (final habit in _habits) {
      final streak = longestStreak(habit.id);
      if (streak > best) best = streak;
    }
    return best;
  }

  int get totalCheckIns {
    var total = 0;
    for (final habit in _habits) {
      total += _completions[habit.id]?.length ?? 0;
    }
    return total;
  }

  List<DayProgress> weekProgress({int days = 7}) {
    final end = today;
    final total = _habits.length;
    return List<DayProgress>.generate(days, (index) {
      final day = addDays(end, index - (days - 1));
      return DayProgress(
        date: day,
        done: completedOn(day),
        total: total,
      );
    });
  }

  double? get weekRate {
    var done = 0;
    var total = 0;
    for (final day in weekProgress()) {
      done += day.done;
      total += day.total;
    }
    return total == 0 ? null : done / total;
  }

  int get perfectDaysThisWeek =>
      weekProgress().where((day) => day.isComplete).length;

  int completedInLastWeek(String habitId, {int days = 7}) {
    var count = 0;
    final end = today;
    for (var i = 0; i < days; i++) {
      if (isDone(habitId, addDays(end, -i))) count++;
    }
    return count;
  }
}
