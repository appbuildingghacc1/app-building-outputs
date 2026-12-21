const List<String> _weekdayShort = <String>[
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

const List<String> _weekdayLong = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> _monthShort = <String>[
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

const List<String> _monthLong = <String>[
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

DateTime addDays(DateTime value, int days) =>
    DateTime(value.year, value.month, value.day + days);

int dateKey(DateTime value) => value.year * 10000 + value.month * 100 + value.day;

String shortWeekday(DateTime value) => _weekdayShort[value.weekday - 1];

String longWeekday(DateTime value) => _weekdayLong[value.weekday - 1];

String shortMonth(DateTime value) => _monthShort[value.month - 1];

String longMonth(DateTime value) => _monthLong[value.month - 1];

String friendlyDate(DateTime value) =>
    '${longWeekday(value)}, ${longMonth(value)} ${value.day}';

List<DateTime> lastSevenDays(DateTime today) {
  final DateTime base = dateOnly(today);
  return <DateTime>[for (int i = 6; i >= 0; i--) addDays(base, -i)];
}
