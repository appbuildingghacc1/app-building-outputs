const List<String> _weekdayLong = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> _weekdayShort = <String>[
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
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

String twoDigits(int value) => value.toString().padLeft(2, '0');

/// Stable, timezone-free key used to store a day's completions.
String dayKey(DateTime date) =>
    '${date.year}-${twoDigits(date.month)}-${twoDigits(date.day)}';

DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

DateTime today() => dateOnly(DateTime.now());

String weekdayLong(DateTime date) => _weekdayLong[date.weekday - 1];

String weekdayShort(DateTime date) => _weekdayShort[date.weekday - 1];

String weekdayInitial(DateTime date) => weekdayShort(date).substring(0, 1);

String monthLong(DateTime date) => _monthLong[date.month - 1];

String longDate(DateTime date) =>
    '${weekdayLong(date)}, ${date.day} ${monthLong(date)}';

String shortDate(DateTime date) =>
    '${weekdayShort(date)} ${date.day} ${monthLong(date).substring(0, 3)}';

/// The last [count] days, oldest first, ending on [end].
List<DateTime> lastDays(int count, {DateTime? end}) {
  final last = dateOnly(end ?? DateTime.now());
  return List<DateTime>.generate(
    count,
    (int index) => last.subtract(Duration(days: count - 1 - index)),
  );
}
