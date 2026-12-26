const List<String> _arabicMonths = <String>[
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

const List<String> _arabicWeekdays = <String>[
  'الاثنين',
  'الثلاثاء',
  'الأربعاء',
  'الخميس',
  'الجمعة',
  'السبت',
  'الأحد',
];

const Map<String, String> _htmlEntities = <String, String>{
  'quot': '"',
  'apos': "'",
  'lt': '<',
  'gt': '>',
  'amp': '&',
  'nbsp': ' ',
  'ndash': '–',
  'mdash': '—',
  'hellip': '…',
  'laquo': '«',
  'raquo': '»',
  'ldquo': '“',
  'rdquo': '”',
  'lsquo': '‘',
  'rsquo': '’',
  'sbquo': '‚',
  'bdquo': '„',
  'copy': '©',
  'reg': '®',
  'trade': '™',
  'middot': '·',
  'bull': '•',
  'zwnj': '\u200C',
  'zwj': '\u200D',
  'rlm': '\u200F',
  'lrm': '\u200E',
};

String toArabicDigits(Object value) {
  const String eastern = '٠١٢٣٤٥٦٧٨٩';
  final String source = value.toString();
  final StringBuffer buffer = StringBuffer();
  for (final int rune in source.runes) {
    if (rune >= 48 && rune <= 57) {
      buffer.write(eastern[rune - 48]);
    } else {
      buffer.writeCharCode(rune);
    }
  }
  return buffer.toString();
}

String cleanInline(String input) {
  return input.replaceAll(RegExp(r'\s+'), ' ').trim();
}

String _decodeEntities(String input) {
  return input.replaceAllMapped(
    RegExp(r'&(#x?[0-9a-fA-F]+|[a-zA-Z]+);'),
    (Match match) {
      final String body = match.group(1) ?? '';
      if (body.startsWith('#x') || body.startsWith('#X')) {
        final int? code = int.tryParse(body.substring(2), radix: 16);
        if (code != null && code > 0 && code <= 0x10FFFF) {
          return String.fromCharCode(code);
        }
        return match.group(0) ?? '';
      }
      if (body.startsWith('#')) {
        final int? code = int.tryParse(body.substring(1));
        if (code != null && code > 0 && code <= 0x10FFFF) {
          return String.fromCharCode(code);
        }
        return match.group(0) ?? '';
      }
      return _htmlEntities[body] ?? match.group(0) ?? '';
    },
  );
}

String stripHtml(String input) {
  String text = input;
  text = text.replaceAll(
    RegExp(r'<script[^>]*>[\s\S]*?</script>', caseSensitive: false),
    ' ',
  );
  text = text.replaceAll(
    RegExp(r'<style[^>]*>[\s\S]*?</style>', caseSensitive: false),
    ' ',
  );
  text = text.replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n');
  text = text.replaceAll(RegExp(r'</p\s*>', caseSensitive: false), '\n\n');
  text = text.replaceAll(
      RegExp(r'</(div|h[1-6]|li|blockquote)\s*>', caseSensitive: false),
      '\n\n');
  text = text.replaceAll(RegExp(r'<[^>]+>'), ' ');
  text = _decodeEntities(text);
  text = text.replaceAll('\u00A0', ' ');
  text = text.replaceAll('\u200B', '');
  return text;
}

String cleanBodyText(String input) {
  String text = stripHtml(input);
  text = text.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
  text = text.replaceAll(RegExp(r'[ \t\f\v]+'), ' ');
  text = text.replaceAll(RegExp(r' *\n *'), '\n');
  text = text.replaceAll(RegExp(r'\n{3,}'), '\n\n');
  text = text.replaceAll(RegExp(r' +'), ' ');
  return text.trim();
}

String cleanTitle(String input) => cleanInline(_decodeEntities(input));

String makeSummary(String description, String body) {
  String text = cleanInline(description);
  if (text.isEmpty) {
    text = cleanInline(body);
  }
  if (text.length > 250) {
    final int cut = text.lastIndexOf(' ', 250);
    final int end = cut > 150 ? cut : 250;
    text = '${text.substring(0, end).trimRight()}…';
  }
  return text;
}

String formatShortDate(DateTime date) {
  final DateTime local = date.toLocal();
  return '${toArabicDigits(local.day)} ${_arabicMonths[local.month - 1]} ${toArabicDigits(local.year)}';
}

String formatFullDate(DateTime date) {
  final DateTime local = date.toLocal();
  final String weekday = _arabicWeekdays[(local.weekday - 1) % 7];
  final int hour12 = local.hour % 12 == 0 ? 12 : local.hour % 12;
  final String minute = local.minute.toString().padLeft(2, '0');
  final String period = local.hour < 12 ? 'ص' : 'م';
  return '$weekday، ${formatShortDate(date)}، ${toArabicDigits('$hour12:$minute')} $period';
}

String _ago(
  int count, {
  required String one,
  required String two,
  required String few,
  required String many,
}) {
  if (count == 1) return 'قبل $one';
  if (count == 2) return 'قبل $two';
  if (count >= 3 && count <= 10) {
    return 'قبل ${toArabicDigits(count)} $few';
  }
  return 'قبل ${toArabicDigits(count)} $many';
}

String formatRelative(DateTime date, {DateTime? now}) {
  Duration diff = (now ?? DateTime.now()).toUtc().difference(date.toUtc());
  if (diff.isNegative) diff = Duration.zero;
  if (diff.inMinutes < 1) return 'الآن';
  if (diff.inMinutes < 60) {
    return _ago(diff.inMinutes,
        one: 'دقيقة', two: 'دقيقتين', few: 'دقائق', many: 'دقيقة');
  }
  if (diff.inHours < 24) {
    return _ago(diff.inHours,
        one: 'ساعة', two: 'ساعتين', few: 'ساعات', many: 'ساعة');
  }
  if (diff.inDays < 7) {
    return _ago(diff.inDays,
        one: 'يوم', two: 'يومين', few: 'أيام', many: 'يومًا');
  }
  return formatShortDate(date);
}

String arabicCount(
  int count, {
  required String one,
  required String two,
  required String few,
  required String many,
}) {
  if (count == 1) return one;
  if (count == 2) return two;
  final String digits = toArabicDigits(count);
  if (count >= 3 && count <= 10) return '$digits $few';
  return '$digits $many';
}

String storiesCountLabel(int count) => arabicCount(
      count,
      one: 'قصة واحدة',
      two: 'قصتان',
      few: 'قصص',
      many: 'قصة',
    );

String sourcesCountLabel(int count) => arabicCount(
      count,
      one: 'مصدر واحد',
      two: 'مصدرين',
      few: 'مصادر',
      many: 'مصدرًا',
    );

String savedCountLabel(int count) => arabicCount(
      count,
      one: 'قصة واحدة',
      two: 'قصتان',
      few: 'قصص',
      many: 'قصة',
    );

String readingTimeLabel(int minutes) {
  if (minutes <= 1) return 'قراءة في دقيقة واحدة';
  if (minutes == 2) return 'قراءة في دقيقتين';
  if (minutes <= 10) return 'قراءة في ${toArabicDigits(minutes)} دقائق';
  return 'قراءة في ${toArabicDigits(minutes)} دقيقة';
}

DateTime? _parseRfc822(String raw) {
  final RegExpMatch? match = RegExp(
    r'^(?:[A-Za-z]{3},\s*)?(\d{1,2})\s+([A-Za-z]{3})\s+(\d{4})\s+(\d{1,2}):(\d{2})(?::(\d{2}))?\s*([+-]\d{4}|[A-Za-z]{1,5})?',
  ).firstMatch(raw);
  if (match == null) return null;
  const Map<String, int> months = <String, int>{
    'jan': 1,
    'feb': 2,
    'mar': 3,
    'apr': 4,
    'may': 5,
    'jun': 6,
    'jul': 7,
    'aug': 8,
    'sep': 9,
    'oct': 10,
    'nov': 11,
    'dec': 12,
  };
  final int? month = months[match.group(2)!.toLowerCase()];
  if (month == null) return null;
  final int day = int.parse(match.group(1)!);
  final int year = int.parse(match.group(3)!);
  final int hour = int.parse(match.group(4)!);
  final int minute = int.parse(match.group(5)!);
  final int second = int.tryParse(match.group(6) ?? '') ?? 0;
  final DateTime asUtc = DateTime.utc(year, month, day, hour, minute, second);
  final String? zone = match.group(7);
  int offsetMinutes = 0;
  if (zone != null) {
    final RegExpMatch? numeric =
        RegExp(r'^([+-])(\d{2})(\d{2})$').firstMatch(zone);
    if (numeric != null) {
      final int sign = numeric.group(1) == '-' ? -1 : 1;
      offsetMinutes = sign *
          (int.parse(numeric.group(2)!) * 60 + int.parse(numeric.group(3)!));
    }
  }
  return asUtc.subtract(Duration(minutes: offsetMinutes)).toUtc();
}

DateTime parseFeedDate(String raw) {
  final String value = raw.trim();
  if (value.isEmpty) return DateTime.now().toUtc();
  final DateTime? iso = DateTime.tryParse(value);
  if (iso != null) return iso.toUtc();
  final DateTime? rfc = _parseRfc822(value);
  if (rfc != null) return rfc;
  return DateTime.now().toUtc();
}

int stableHash(String input) {
  int hash = 0x811C9DC5;
  for (final int unit in input.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  return hash;
}
