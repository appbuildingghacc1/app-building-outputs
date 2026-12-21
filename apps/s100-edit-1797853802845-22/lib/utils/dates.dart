const List<String> _weekdayNames = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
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

DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

String dayKey(DateTime value) {
  final DateTime day = dateOnly(value);
  final String month = day.month.toString().padLeft(2, '0');
  final String number = day.day.toString().padLeft(2, '0');
  return '${day.year}-$month-$number';
}

String formatLongDate(DateTime value) =>
    '${_weekdayNames[value.weekday - 1]}, ${_monthNames[value.month - 1]} ${value.day}';

String weekdayLetter(DateTime value) =>
    const <String>['M', 'T', 'W', 'T', 'F', 'S', 'S'][value.weekday - 1];

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;
