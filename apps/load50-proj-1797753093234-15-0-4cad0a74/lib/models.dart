class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.colorValue,
    Set<String>? completedOn,
  }) : completedOn = completedOn ?? <String>{};

  final String id;
  final String name;
  final String emoji;
  final int colorValue;
  final Set<String> completedOn;
}

class DaySummary {
  const DaySummary({
    required this.date,
    required this.completed,
    required this.total,
    required this.isToday,
  });

  final DateTime date;
  final int completed;
  final int total;
  final bool isToday;

  double get ratio => total == 0 ? 0 : completed / total;
}

DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

String dayKey(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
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

String formatFullDate(DateTime date) {
  final weekday = _weekdayNames[date.weekday - 1];
  final month = _monthNames[date.month - 1];
  return '$weekday, $month ${date.day}';
}

String weekdayShort(DateTime date) {
  final name = _weekdayNames[date.weekday - 1];
  return name.substring(0, 3);
}
