DateTime startOfDay(DateTime date) => DateTime(date.year, date.month, date.day);

String dayKey(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

int daysBetween(DateTime from, DateTime to) {
  final a = DateTime.utc(from.year, from.month, from.day);
  final b = DateTime.utc(to.year, to.month, to.day);
  return b.difference(a).inDays.abs();
}

const List<String> _shortWeekdays = ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'];

const List<String> _longWeekdays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> _longMonths = [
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

String shortWeekday(DateTime date) => _shortWeekdays[date.weekday - 1];

String longWeekday(DateTime date) => _longWeekdays[date.weekday - 1];

String longMonth(DateTime date) => _longMonths[date.month - 1];

String shortDate(DateTime date) => '${date.day} ${longMonth(date).substring(0, 3)}';

String fullDate(DateTime date) =>
    '${longWeekday(date)}, ${date.day} ${longMonth(date)}';

String daysAgoLabel(int days) => days == 1 ? '1 day ago' : '$days days ago';
