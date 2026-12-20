DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

DateTime addDays(DateTime value, int days) {
  final date = dateOnly(value);
  return DateTime(date.year, date.month, date.day + days);
}

String dayKey(DateTime value) {
  final date = dateOnly(value);
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

const _weekdays = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const _months = <String>[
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

String weekdayName(DateTime value) => _weekdays[value.weekday - 1];

String shortWeekday(DateTime value) =>
    _weekdays[value.weekday - 1].substring(0, 1);

String monthName(DateTime value) => _months[value.month - 1];

String monthShort(DateTime value) => _months[value.month - 1].substring(0, 3);

String longDate(DateTime value) =>
    '${weekdayName(value)}, ${monthName(value)} ${value.day}';

String shortDate(DateTime value) => '${monthShort(value)} ${value.day}';
