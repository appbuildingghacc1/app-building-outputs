const List<String> _weekdays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> _shortWeekdays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

const List<String> _months = [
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

/// Normalizes a date to midnight so comparisons ignore time of day.
DateTime dayOnly(DateTime date) => DateTime(date.year, date.month, date.day);

/// Stable key used to store a day inside a habit's completion set.
String dateKey(DateTime date) {
  final d = dayOnly(date);
  final month = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return '${d.year}-$month-$day';
}

/// Returns the calendar day before [date], handling month/year boundaries.
DateTime previousDay(DateTime date) =>
    DateTime(date.year, date.month, date.day - 1);

/// Returns the candidate day [daysAgo] days before today.
DateTime daysAgo(DateTime today, int daysAgo) =>
    DateTime(today.year, today.month, today.day - daysAgo);

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

String fullWeekday(DateTime date) => _weekdays[date.weekday - 1];

String shortWeekday(DateTime date) => _shortWeekdays[date.weekday - 1];

String monthName(DateTime date) => _months[date.month - 1];

/// e.g. "Monday, December 14".
String friendlyDate(DateTime date) =>
    '${fullWeekday(date)}, ${monthName(date)} ${date.day}';
