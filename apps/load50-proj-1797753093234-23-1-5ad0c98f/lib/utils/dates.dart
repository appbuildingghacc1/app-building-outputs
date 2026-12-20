const List<String> _weekdays = <String>[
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

const List<String> _monthsShort = <String>[
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

const List<String> _weekdayLetters = <String>['M', 'T', 'W', 'T', 'F', 'S', 'S'];

DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

String dayKey(DateTime date) {
  final DateTime d = dateOnly(date);
  final String month = d.month.toString().padLeft(2, '0');
  final String day = d.day.toString().padLeft(2, '0');
  return '${d.year.toString().padLeft(4, '0')}-$month-$day';
}

String weekdayLetter(DateTime date) => _weekdayLetters[date.weekday - 1];

String weekdayShort(DateTime date) => _weekdaysShort[date.weekday - 1];

String formatLongDate(DateTime date) =>
    '${_weekdays[date.weekday - 1]}, ${_monthsShort[date.month - 1]} ${date.day}';

bool sameDay(DateTime a, DateTime b) => dayKey(a) == dayKey(b);
