import 'dart:math' as math;

import 'package:flutter/material.dart';

enum HabitSlot {
  morning('Morning', Icons.wb_twilight_rounded),
  midday('Midday', Icons.light_mode_outlined),
  evening('Evening', Icons.nights_stay_outlined),
  anytime('Anytime', Icons.all_inclusive_rounded);

  const HabitSlot(this.label, this.icon);

  final String label;
  final IconData icon;
}

enum HabitIcon {
  breathe('Breathe', Icons.air_rounded),
  walk('Walk', Icons.directions_walk_rounded),
  water('Water', Icons.water_drop_outlined),
  unplug('Unplug', Icons.phonelink_erase_rounded),
  stretch('Stretch', Icons.self_improvement_rounded),
  journal('Journal', Icons.edit_note_rounded),
  music('Music', Icons.headphones_rounded),
  windDown('Wind down', Icons.bedtime_outlined);

  const HabitIcon(this.label, this.icon);

  final String label;
  final IconData icon;
}

@immutable
class Habit {
  const Habit({
    required this.id,
    required this.title,
    required this.note,
    required this.icon,
    required this.slot,
    this.isActive = true,
  });

  final String id;
  final String title;
  final String note;
  final HabitIcon icon;
  final HabitSlot slot;
  final bool isActive;

  Habit copyWith({
    String? title,
    String? note,
    HabitIcon? icon,
    HabitSlot? slot,
    bool? isActive,
  }) {
    return Habit(
      id: id,
      title: title ?? this.title,
      note: note ?? this.note,
      icon: icon ?? this.icon,
      slot: slot ?? this.slot,
      isActive: isActive ?? this.isActive,
    );
  }
}

class DayRecord {
  DayRecord({
    required this.day,
    required this.plannedCount,
    this.finished = false,
    Set<String>? doneHabitIds,
  }) : doneHabitIds = doneHabitIds ?? <String>{};

  final int day;
  final Set<String> doneHabitIds;
  int plannedCount;
  bool finished;

  int get doneCount {
    if (plannedCount <= 0) return 0;
    return math.min(doneHabitIds.length, plannedCount);
  }

  double get completion {
    if (plannedCount <= 0) return 0;
    return (doneHabitIds.length / plannedCount).clamp(0.0, 1.0).toDouble();
  }
}

class AppState extends ChangeNotifier {
  AppState({DateTime? today})
      : _today = DateUtils.dateOnly(today ?? DateTime.now()) {
    _habits.addAll(_seedHabits());
    _startDate = DateTime(
      _today.year,
      _today.month,
      _today.day - (_currentDay - 1),
    );
    _logs.addAll(_seedHistory());
  }

  static const int totalDays = 90;
  static const int _currentDay = 24;
  static const List<String> _seedHabitIds = [
    'breathe',
    'walk',
    'unplug',
    'water',
    'wind_down',
  ];

  final DateTime _today;
  late final DateTime _startDate;
  final List<Habit> _habits = [];
  final Map<int, DayRecord> _logs = {};
  int _nextHabitId = 1;

  int get currentDay => _currentDay;
  DateTime get today => _today;
  DateTime get startDate => _startDate;

  List<Habit> get activeHabits =>
      _habits.where((habit) => habit.isActive).toList(growable: false);

  List<Habit> get pausedHabits =>
      _habits.where((habit) => !habit.isActive).toList(growable: false);

  List<Habit> get allHabits => List.unmodifiable(_habits);

  Set<String> get _activeIds => activeHabits.map((habit) => habit.id).toSet();

  DateTime dateForDay(int day) =>
      DateTime(_startDate.year, _startDate.month, _startDate.day + day - 1);

  DayRecord? recordForDay(int day) => _logs[day];

  bool get todayFinished => _logs[_currentDay]?.finished ?? false;

  int get todayPlannedCount {
    final record = _logs[_currentDay];
    if (record != null && record.finished) return record.plannedCount;
    return activeHabits.length;
  }

  int get todayDoneCount {
    final record = _logs[_currentDay];
    if (record == null) return 0;
    if (record.finished) return record.doneCount;
    final active = _activeIds;
    return record.doneHabitIds.where(active.contains).length;
  }

  double get todayCompletion {
    final planned = todayPlannedCount;
    if (planned <= 0) return 0;
    return (todayDoneCount / planned).clamp(0.0, 1.0).toDouble();
  }

  bool isHabitDoneToday(String habitId) {
    final record = _logs[_currentDay];
    if (record == null) return false;
    if (record.finished) return record.doneHabitIds.contains(habitId);
    return record.doneHabitIds.contains(habitId) &&
        _habits.any((habit) => habit.id == habitId && habit.isActive);
  }

  void toggleHabit(String habitId) {
    final record = _logs[_currentDay];
    if (record != null && record.finished) return;
    if (!_activeIds.contains(habitId)) return;

    final activeRecord = record ??
        (_logs[_currentDay] = DayRecord(
          day: _currentDay,
          plannedCount: activeHabits.length,
        ));
    if (!activeRecord.doneHabitIds.add(habitId)) {
      activeRecord.doneHabitIds.remove(habitId);
    }
    activeRecord.plannedCount = activeHabits.length;
    notifyListeners();
  }

  void finishToday() {
    final active = activeHabits;
    if (active.isEmpty) return;
    final activeIds = active.map((habit) => habit.id).toSet();
    final existing = _logs[_currentDay];
    final done = existing == null
        ? <String>{}
        : existing.doneHabitIds.where(activeIds.contains).toSet();
    _logs[_currentDay] = DayRecord(
      day: _currentDay,
      plannedCount: active.length,
      finished: true,
      doneHabitIds: done,
    );
    notifyListeners();
  }

  void reopenToday() {
    final record = _logs[_currentDay];
    if (record == null || !record.finished) return;
    final activeIds = _activeIds;
    record.finished = false;
    record.doneHabitIds.removeWhere((id) => !activeIds.contains(id));
    record.plannedCount = activeIds.length;
    notifyListeners();
  }

  void addHabit({
    required String title,
    required String note,
    required HabitIcon icon,
    required HabitSlot slot,
  }) {
    _habits.add(
      Habit(
        id: 'custom_${_nextHabitId++}',
        title: title,
        note: note,
        icon: icon,
        slot: slot,
      ),
    );
    _syncTodayAfterActiveChange();
    notifyListeners();
  }

  void updateHabit(Habit updated) {
    final index = _habits.indexWhere((habit) => habit.id == updated.id);
    if (index < 0) return;
    final wasActive = _habits[index].isActive;
    _habits[index] = updated;
    if (wasActive != updated.isActive) {
      _syncTodayAfterActiveChange();
    }
    notifyListeners();
  }

  void deleteHabit(String habitId) {
    final index = _habits.indexWhere((habit) => habit.id == habitId);
    if (index < 0) return;
    final wasActive = _habits[index].isActive;
    _habits.removeAt(index);
    if (wasActive) {
      _syncTodayAfterActiveChange();
    }
    notifyListeners();
  }

  void _syncTodayAfterActiveChange() {
    final record = _logs[_currentDay];
    if (record == null) return;
    final activeIds = _activeIds;
    record.finished = false;
    record.doneHabitIds.removeWhere((id) => !activeIds.contains(id));
    record.plannedCount = activeIds.length;
  }

  bool isDayFinished(int day) {
    if (day == _currentDay) return todayFinished;
    return _logs[day]?.finished ?? false;
  }

  bool isDayMissed(int day) {
    return day < _currentDay && !isDayFinished(day);
  }

  double completionForDay(int day) {
    if (day < 1 || day > totalDays || day > _currentDay) return 0;
    if (day == _currentDay) return todayCompletion;
    final record = _logs[day];
    if (record == null || !record.finished) return 0;
    return record.completion;
  }

  int doneForDay(int day) {
    if (day == _currentDay) return todayDoneCount;
    final record = _logs[day];
    if (record == null || !record.finished) return 0;
    return record.doneCount;
  }

  int plannedForDay(int day) {
    if (day == _currentDay) return todayPlannedCount;
    final record = _logs[day];
    if (record == null || !record.finished) return 0;
    return record.plannedCount;
  }

  int get checkInCount => _logs.values
      .where((record) => record.day <= _currentDay && record.finished)
      .length;

  int get currentStreak {
    var day = _currentDay;
    final todayRecord = _logs[_currentDay];
    if (todayRecord == null || !todayRecord.finished) {
      day -= 1;
    }
    var streak = 0;
    while (day >= 1) {
      final record = _logs[day];
      if (record != null && record.finished) {
        streak += 1;
        day -= 1;
      } else {
        break;
      }
    }
    return streak;
  }

  int get bestStreak {
    var best = 0;
    var run = 0;
    for (var day = 1; day <= _currentDay; day++) {
      final record = _logs[day];
      if (record != null && record.finished) {
        run += 1;
        if (run > best) best = run;
      } else {
        run = 0;
      }
    }
    return best;
  }

  int get missedDayCount {
    var missed = 0;
    for (var day = 1; day <= _currentDay; day++) {
      if (day == _currentDay && !todayFinished) continue;
      if (!isDayFinished(day)) missed += 1;
    }
    return missed;
  }

  double get averageCompletion {
    final finished = _logs.values
        .where(
          (record) =>
              record.day <= _currentDay &&
              record.finished &&
              record.plannedCount > 0,
        )
        .toList(growable: false);
    if (finished.isEmpty) return 0;
    final total = finished.fold<double>(
      0,
      (sum, record) => sum + record.completion,
    );
    return total / finished.length;
  }

  List<int> get recentDays {
    final first = math.max(1, _currentDay - 4);
    return [for (var day = first; day <= _currentDay; day++) day];
  }

  String get journeyNote {
    if (checkInCount == 0) {
      return 'Every journey starts with one check-in. Today is a good day to begin.';
    }
    final percent = (averageCompletion * 100).round();
    final times = checkInCount == 1 ? 'time' : 'times';
    if (percent >= 80) {
      return 'You have checked in $checkInCount $times and followed through on about $percent% of your habits. Steady beats perfect.';
    }
    return 'You have checked in $checkInCount $times. Lighter days count too. Keep listening to what you need.';
  }

  List<Habit> _seedHabits() {
    return const [
      Habit(
        id: 'breathe',
        title: 'Box breathing',
        note:
            'Four slow rounds: in for four, hold four, out for four, hold four.',
        icon: HabitIcon.breathe,
        slot: HabitSlot.morning,
      ),
      Habit(
        id: 'walk',
        title: 'Step outside',
        note: 'Take a ten-minute walk and leave your phone behind.',
        icon: HabitIcon.walk,
        slot: HabitSlot.midday,
      ),
      Habit(
        id: 'unplug',
        title: 'Unplug break',
        note: 'Step away from screens and roll your shoulders for a minute.',
        icon: HabitIcon.unplug,
        slot: HabitSlot.midday,
      ),
      Habit(
        id: 'water',
        title: 'Drink water',
        note: 'Refill your glass and take three slow sips.',
        icon: HabitIcon.water,
        slot: HabitSlot.anytime,
      ),
      Habit(
        id: 'wind_down',
        title: 'Evening wind-down',
        note: 'Write one line about today, then dim the lights.',
        icon: HabitIcon.windDown,
        slot: HabitSlot.evening,
      ),
    ];
  }

  Map<int, DayRecord> _seedHistory() {
    const completedPerDay = [
      5,
      4,
      5,
      3,
      4,
      5,
      2,
      0,
      4,
      5,
      4,
      5,
      3,
      4,
      5,
      5,
      0,
      5,
      4,
      5,
      5,
      5,
      4,
    ];
    final logs = <int, DayRecord>{};
    for (var day = 1; day < _currentDay; day++) {
      final count = completedPerDay[day - 1];
      if (count == 0) continue;
      logs[day] = DayRecord(
        day: day,
        plannedCount: _seedHabitIds.length,
        finished: true,
        doneHabitIds: _seedHabitIds.take(count).toSet(),
      );
    }
    return logs;
  }
}

class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState state,
    required super.child,
  }) : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'No AppStateScope found in context.');
    return scope!.notifier!;
  }
}

const List<String> _weekdayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> _monthNames = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

String formatLongDate(DateTime date) {
  return '${_weekdayNames[date.weekday - 1]}, '
      '${_monthNames[date.month - 1]} ${date.day}';
}

String formatShortDate(DateTime date) {
  return '${_monthNames[date.month - 1].substring(0, 3)} ${date.day}';
}
