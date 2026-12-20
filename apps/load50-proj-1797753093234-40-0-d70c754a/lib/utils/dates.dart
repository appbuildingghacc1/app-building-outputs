const List<String> _weekdayNames = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> _weekdayShortNames = <String>[
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

const List<String> _weekdayLetters = <String>[
  'M',
  'T',
  'W',
  'T',
  'F',
  'S',
  'S',
];

const List<String> _monthNames = <String>[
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

DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

DateTime addDays(DateTime date, int days) =>
    DateTime(date.year, date.month, date.day + days);

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

String dayKey(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year.toString().padLeft(4, '0')}-$month-$day';
}

String weekdayLong(DateTime date) => _weekdayNames[date.weekday - 1];

String weekdayShort(DateTime date) => _weekdayShortNames[date.weekday - 1];

String weekdayLetter(DateTime date) => _weekdayLetters[date.weekday - 1];

String monthLong(DateTime date) => _monthNames[date.month - 1];

String formatFullDate(DateTime date) =>
    '${weekdayLong(date)}, ${date.day} ${monthLong(date)}';

String formatCompactDate(DateTime date) =>
    '${weekdayShort(date)} ${date.day} ${monthLong(date).substring(0, 3)}';

String relativeDayLabel(DateTime date, DateTime today) {
  if (isSameDay(date, today)) {
    return 'Today';
  }
  if (isSameDay(date, addDays(today, -1))) {
    return 'Yesterday';
  }
  return 'Looking back';
}
