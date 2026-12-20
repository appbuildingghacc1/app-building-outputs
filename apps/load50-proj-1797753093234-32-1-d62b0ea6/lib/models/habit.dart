import 'dart:math' as math;

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.createdAt,
    Set<String>? completions,
  }) : _completions = completions ?? <String>{};

  final String id;
  final String name;
  final String emoji;
  final DateTime createdAt;
  final Set<String> _completions;

  static String dayKey(DateTime day) {
    final month = day.month.toString().padLeft(2, '0');
    final dayOfMonth = day.day.toString().padLeft(2, '0');
    return '${day.year}-$month-$dayOfMonth';
  }

  bool isDone(DateTime day) => _completions.contains(dayKey(day));

  void toggle(DateTime day) {
    final key = dayKey(day);
    if (!_completions.remove(key)) {
      _completions.add(key);
    }
  }

  int get totalCheckIns => _completions.length;

  int currentStreak(DateTime now) {
    var day = DateTime(now.year, now.month, now.day);
    if (!isDone(day)) {
      day = day.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (isDone(day)) {
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int longestStreak() {
    if (_completions.isEmpty) {
      return 0;
    }
    final days = _completions.map(_parseKey).toList()..sort();
    var best = 1;
    var run = 1;
    for (var i = 1; i < days.length; i++) {
      final gap = days[i].difference(days[i - 1]).inDays;
      if (gap == 1) {
        run++;
        best = math.max(best, run);
      } else if (gap > 1) {
        run = 1;
      }
    }
    return best;
  }

  static DateTime _parseKey(String key) {
    final parts = key.split('-').map(int.parse).toList();
    return DateTime(parts[0], parts[1], parts[2]);
  }
}
