const List<String> monthNames = [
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

const List<String> weekdayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> weekdayInitials = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

String dateKey(DateTime value) {
  final month = value.month.toString().padLeft(2, '0');
  final day = value.day.toString().padLeft(2, '0');
  return '${value.year.toString().padLeft(4, '0')}-$month-$day';
}

DateTime addDays(DateTime day, int offset) =>
    DateTime(day.year, day.month, day.day + offset);

String friendlyDate(DateTime value) =>
    '${weekdayNames[value.weekday - 1]}, ${monthNames[value.month - 1]} ${value.day}';

String weekdayInitial(DateTime value) => weekdayInitials[value.weekday - 1];
