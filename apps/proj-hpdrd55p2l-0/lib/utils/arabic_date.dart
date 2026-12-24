const List<String> _weekdaysFull = [
  'الاثنين',
  'الثلاثاء',
  'الأربعاء',
  'الخميس',
  'الجمعة',
  'السبت',
  'الأحد',
];

const List<String> _weekdaysShort = [
  'إث',
  'ثل',
  'أر',
  'خم',
  'جم',
  'سب',
  'أح',
];

const List<String> _months = [
  'يناير',
  'فبراير',
  'مارس',
  'أبريل',
  'مايو',
  'يونيو',
  'يوليو',
  'أغسطس',
  'سبتمبر',
  'أكتوبر',
  'نوفمبر',
  'ديسمبر',
];

/// Example: الاثنين، 24 ديسمبر
String formatFullDate(DateTime date) =>
    '${_weekdaysFull[date.weekday - 1]}، ${date.day} ${_months[date.month - 1]}';

/// Two-letter weekday label used in compact weekly rows.
String shortWeekday(DateTime date) => _weekdaysShort[date.weekday - 1];

/// Arabic-friendly streak wording: 1 -> يوم واحد, 2 -> يومان, 3..10 -> أيام.
String streakLabel(int days) {
  if (days <= 0) return 'لا سلسلة بعد';
  if (days == 1) return 'يوم واحد';
  if (days == 2) return 'يومان';
  if (days <= 10) return '$days أيام';
  return '$days يومًا';
}
