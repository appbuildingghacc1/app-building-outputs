const List<String> _weekdaysLong = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> _weekdaysShort = <String>[
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

const List<String> _monthsLong = <String>[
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

String fullDate(DateTime date) {
  final weekday = _weekdaysLong[date.weekday - 1];
  final month = _monthsLong[date.month - 1];
  return '$weekday, $month ${date.day}';
}

String shortWeekday(DateTime date) => _weekdaysShort[date.weekday - 1];

String greetingFor(DateTime time) {
  final hour = time.hour;
  if (hour < 5) {
    return 'Good night';
  }
  if (hour < 12) {
    return 'Good morning';
  }
  if (hour < 17) {
    return 'Good afternoon';
  }
  return 'Good evening';
}
