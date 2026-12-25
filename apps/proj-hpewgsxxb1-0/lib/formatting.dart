String relativeArabic(DateTime date, {DateTime? now}) {
  final diff = (now ?? DateTime.now()).difference(date);
  if (diff.isNegative || diff.inMinutes < 1) {
    return 'الآن';
  }
  if (diff.inMinutes < 60) {
    return 'قبل ${_plural(diff.inMinutes, 'دقيقة', 'دقيقتين', 'دقائق', 'دقيقة')}';
  }
  if (diff.inHours < 24) {
    return 'قبل ${_plural(diff.inHours, 'ساعة', 'ساعتين', 'ساعات', 'ساعة')}';
  }
  if (diff.inDays == 1) {
    return 'أمس';
  }
  if (diff.inDays < 7) {
    return 'قبل ${_plural(diff.inDays, 'يوم', 'يومين', 'أيام', 'يومًا')}';
  }
  final weeks = diff.inDays ~/ 7;
  if (weeks == 1) {
    return 'قبل أسبوع';
  }
  if (weeks == 2) {
    return 'قبل أسبوعين';
  }
  if (weeks <= 10) {
    return 'قبل $weeks أسابيع';
  }
  return 'قبل $weeks أسبوعًا';
}

String _plural(
  int n,
  String singular,
  String dual,
  String plural,
  String accusative,
) {
  if (n == 1) {
    return singular;
  }
  if (n == 2) {
    return dual;
  }
  if (n >= 3 && n <= 10) {
    return '$n $plural';
  }
  return '$n $accusative';
}

String pagesArabic(int count) {
  if (count == 1) {
    return 'صفحة واحدة';
  }
  if (count == 2) {
    return 'صفحتان';
  }
  if (count >= 3 && count <= 10) {
    return '$count صفحات';
  }
  return '$count صفحة';
}

int countWords(String text) =>
    text.split(RegExp(r'\s+')).where((word) => word.trim().isNotEmpty).length;

String readingTimeArabic(int words) {
  final minutes = (words / 180).ceil().clamp(1, 999);
  if (minutes == 1) {
    return 'دقيقة قراءة';
  }
  if (minutes == 2) {
    return 'دقيقتان';
  }
  if (minutes <= 10) {
    return '$minutes دقائق قراءة';
  }
  return '$minutes دقيقة قراءة';
}
