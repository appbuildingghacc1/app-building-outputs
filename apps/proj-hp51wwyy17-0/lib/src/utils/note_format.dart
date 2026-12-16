const List<String> _weekdays = [
  'الاثنين',
  'الثلاثاء',
  'الأربعاء',
  'الخميس',
  'الجمعة',
  'السبت',
  'الأحد',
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

String _two(int value) => value.toString().padLeft(2, '0');

String formatNoteTime(DateTime date, {DateTime? now}) {
  final reference = now ?? DateTime.now();
  final today = DateTime(reference.year, reference.month, reference.day);
  final day = DateTime(date.year, date.month, date.day);
  final diff = today.difference(day).inDays;
  final time = '${_two(date.hour)}:${_two(date.minute)}';

  if (diff == 0) {
    return 'اليوم، $time';
  }
  if (diff == 1) {
    return 'أمس، $time';
  }
  if (diff > 1 && diff < 7) {
    return '${_weekdays[date.weekday - 1]}، $time';
  }
  return '${date.day} ${_months[date.month - 1]} ${date.year}';
}

String formatNoteCount(int count) {
  if (count == 0) {
    return 'لا توجد ملاحظات محفوظة';
  }
  if (count == 1) {
    return 'ملاحظة واحدة محفوظة';
  }
  if (count == 2) {
    return 'ملاحظتان محفوظتان';
  }
  if (count >= 3 && count <= 10) {
    return '$count ملاحظات محفوظة';
  }
  return '$count ملاحظة محفوظة';
}
