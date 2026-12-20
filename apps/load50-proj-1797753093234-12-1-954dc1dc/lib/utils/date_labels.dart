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

/// e.g. "Sunday, December 20"
String fullDateLabel(DateTime date) {
  final weekday = _weekdayNames[date.weekday - 1];
  final month = _monthNames[date.month - 1];
  return '$weekday, $month ${date.day}';
}

String weekdayLongLabel(DateTime date) => _weekdayNames[date.weekday - 1];

/// Single letter used under the weekly chart bars.
String weekdayShortLabel(DateTime date) => _weekdayNames[date.weekday - 1][0];

String dayStreakLabel(int days) => days == 1 ? '1 day' : '$days days';
