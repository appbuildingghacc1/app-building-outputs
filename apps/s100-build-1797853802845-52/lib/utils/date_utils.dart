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

DateTime addDays(DateTime day, int offset) =>
    DateTime(day.year, day.month, day.day + offset);

int dayKey(DateTime day) => day.year * 10000 + day.month * 100 + day.day;

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

String weekdayLong(DateTime day) => _weekdayNames[day.weekday - 1];

String weekdayShort(DateTime day) =>
    _weekdayNames[day.weekday - 1].substring(0, 3);

String weekdayLetter(DateTime day) =>
    _weekdayNames[day.weekday - 1].substring(0, 1);

String monthName(DateTime day) => _monthNames[day.month - 1];

String formatShortDate(DateTime day) =>
    '${weekdayShort(day)}, ${day.day} ${monthName(day).substring(0, 3)}';

String formatLongDate(DateTime day) =>
    '${weekdayLong(day)}, ${day.day} ${monthName(day)}';

String greetingForHour(int hour) {
  if (hour < 12) return 'Good morning';
  if (hour < 17) return 'Good afternoon';
  return 'Good evening';
}
