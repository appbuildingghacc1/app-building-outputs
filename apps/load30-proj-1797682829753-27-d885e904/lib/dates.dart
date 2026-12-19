const List<String> weekdayShortNames = <String>[
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

const List<String> weekdayLongNames = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> monthShortNames = <String>[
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

DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

DateTime addDays(DateTime date, int days) =>
    DateTime(date.year, date.month, date.day + days);

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

String dayKey(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

String weekdayShort(DateTime date) => weekdayShortNames[date.weekday - 1];

String formatLongDate(DateTime date) =>
    '${weekdayLongNames[date.weekday - 1]}, '
    '${monthShortNames[date.month - 1]} ${date.day}';

List<DateTime> lastSevenDays(DateTime today) {
  final base = dateOnly(today);
  return <DateTime>[for (var i = 6; i >= 0; i--) addDays(base, -i)];
}

String repeatLabel(Set<int> weekdays) {
  if (weekdays.length >= 7) {
    return 'Every day';
  }
  if (weekdays.length == 5 &&
      weekdays.containsAll(const <int>[1, 2, 3, 4, 5])) {
    return 'Weekdays';
  }
  final ordered = <String>[
    for (var day = 1; day <= 7; day++)
      if (weekdays.contains(day)) weekdayShortNames[day - 1],
  ];
  if (ordered.isEmpty) {
    return 'No days selected';
  }
  return ordered.join(', ');
}

String streakLabel(int streak) {
  if (streak <= 0) {
    return 'Start a streak';
  }
  return '$streak day${streak == 1 ? '' : 's'} streak';
}
