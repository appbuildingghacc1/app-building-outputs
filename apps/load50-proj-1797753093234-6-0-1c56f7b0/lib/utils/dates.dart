const List<String> weekdayShortNames = [
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

const List<String> weekdayInitials = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

const List<String> weekdayLongNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> monthShortNames = [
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

const List<String> monthLongNames = [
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

const Set<int> allWeekdays = {
  DateTime.monday,
  DateTime.tuesday,
  DateTime.wednesday,
  DateTime.thursday,
  DateTime.friday,
  DateTime.saturday,
  DateTime.sunday,
};

DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

DateTime addDays(DateTime date, int days) =>
    DateTime(date.year, date.month, date.day + days);

DateTime startOfWeek(DateTime date) {
  final day = dateOnly(date);
  return addDays(day, -(day.weekday - DateTime.monday));
}

bool isSameDate(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

String dateKey(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year.toString().padLeft(4, '0')}-$month-$day';
}

DateTime? dateFromKey(String key) {
  final parts = key.split('-');
  if (parts.length != 3) {
    return null;
  }
  final year = int.tryParse(parts[0]);
  final month = int.tryParse(parts[1]);
  final day = int.tryParse(parts[2]);
  if (year == null || month == null || day == null) {
    return null;
  }
  return DateTime(year, month, day);
}

String weekdayShort(int weekday) => weekdayShortNames[weekday - 1];

String weekdayLong(int weekday) => weekdayLongNames[weekday - 1];

String weekdayInitial(int weekday) => weekdayInitials[weekday - 1];

String monthShort(int month) => monthShortNames[month - 1];

String monthLong(int month) => monthLongNames[month - 1];

String formatFullDate(DateTime date) =>
    '${weekdayLong(date.weekday)}, ${monthLong(date.month)} ${date.day}';

String formatShortDate(DateTime date) =>
    '${weekdayShort(date.weekday)}, ${monthShort(date.month)} ${date.day}';

String formatMonthDay(DateTime date) => '${monthShort(date.month)} ${date.day}';

String formatWeekRange(DateTime weekStart) {
  final weekEnd = addDays(weekStart, 6);
  if (weekStart.year != weekEnd.year) {
    return '${monthShort(weekStart.month)} ${weekStart.day}, ${weekStart.year} to '
        '${monthShort(weekEnd.month)} ${weekEnd.day}, ${weekEnd.year}';
  }
  if (weekStart.month == weekEnd.month) {
    return '${monthShort(weekStart.month)} ${weekStart.day} to ${weekEnd.day}';
  }
  return '${monthShort(weekStart.month)} ${weekStart.day} to '
      '${monthShort(weekEnd.month)} ${weekEnd.day}';
}

String formatWeekdayList(Set<int> weekdays) {
  final ordered = weekdays.toList()..sort();
  return ordered.map(weekdayShort).join(', ');
}
