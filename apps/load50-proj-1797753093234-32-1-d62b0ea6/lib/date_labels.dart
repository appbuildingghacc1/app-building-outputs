const List<String> _weekdays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> _months = [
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

const List<String> _weekdayInitials = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

String formatLongDate(DateTime date) {
  return '${_weekdays[date.weekday - 1]}, ${_months[date.month - 1]} ${date.day}';
}

String weekdayInitial(DateTime date) => _weekdayInitials[date.weekday - 1];

String formatShortDate(DateTime date) {
  return '${_months[date.month - 1].substring(0, 3)} ${date.day}';
}
