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

const List<String> _months = <String>[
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

String formatLongDate(DateTime date) =>
    '${_weekdaysLong[date.weekday - 1]}, ${date.day} ${_months[date.month - 1]}';

String weekdayShort(DateTime date) => _weekdaysShort[date.weekday - 1];

String streakLabel(int streak) {
  if (streak <= 0) {
    return 'Ready when you are';
  }
  if (streak == 1) {
    return '1 day streak';
  }
  return '$streak day streak';
}
