const List<String> _weekdayNames = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> _shortWeekdayNames = <String>[
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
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

String formatLongDate(DateTime value) =>
    '${_weekdayNames[value.weekday - 1]}, ${_monthNames[value.month - 1]} ${value.day}';

String formatShortWeekday(DateTime value) =>
    _shortWeekdayNames[value.weekday - 1];

String greetingFor(DateTime value) {
  if (value.hour < 12) {
    return 'Good morning';
  }
  if (value.hour < 17) {
    return 'Good afternoon';
  }
  return 'Good evening';
}

List<DateTime> lastNDays(DateTime today, int count) {
  return List<DateTime>.generate(
    count,
    (int index) => DateTime(
      today.year,
      today.month,
      today.day - (count - 1 - index),
    ),
  );
}
