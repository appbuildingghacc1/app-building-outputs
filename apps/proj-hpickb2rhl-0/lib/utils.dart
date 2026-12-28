import 'package:flutter/services.dart';

import 'models.dart';

const List<String> sodaMonthNames = [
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

double roundMoney(double value) => (value * 100).round() / 100;

String formatMoney(num value) {
  final negative = value < 0;
  final fixed = value.abs().toStringAsFixed(2);
  final parts = fixed.split('.');
  final whole = parts.first;
  final buffer = StringBuffer();
  for (var i = 0; i < whole.length; i++) {
    if (i > 0 && (whole.length - i) % 3 == 0) {
      buffer.write(',');
    }
    buffer.write(whole[i]);
  }
  return '${negative ? '-' : ''}$buffer.${parts.last}';
}

String formatSdg(num value) => '${formatMoney(value)} SDG';

String formatSignedSdg(double amount, TxDirection direction) {
  final sign = direction == TxDirection.incoming ? '+' : '-';
  return '$sign${formatMoney(amount.abs())} SDG';
}

String formatUnsignedSdg(double amount) => '${formatMoney(amount.abs())} SDG';

String formatAccountNumber(String digits) {
  final clean = digitsOnly(digits);
  final buffer = StringBuffer();
  for (var i = 0; i < clean.length; i += 4) {
    if (i > 0) buffer.write(' ');
    final end = (i + 4 < clean.length) ? i + 4 : clean.length;
    buffer.write(clean.substring(i, end));
  }
  return buffer.toString();
}

String digitsOnly(String input) {
  const arabic = '٠١٢٣٤٥٦٧٨٩';
  const persian = '۰۱۲۳۴۵۶۷۸۹';
  final buffer = StringBuffer();
  for (final rune in input.runes) {
    final ch = String.fromCharCode(rune);
    final ai = arabic.indexOf(ch);
    final pi = persian.indexOf(ch);
    if (ai >= 0) {
      buffer.write(ai);
    } else if (pi >= 0) {
      buffer.write(pi);
    } else if (rune >= 48 && rune <= 57) {
      buffer.write(ch);
    }
  }
  return buffer.toString();
}

String normalizePhone(String raw) {
  var digits = digitsOnly(raw);
  if (digits.startsWith('00')) digits = digits.substring(2);
  if (digits.startsWith('249') && digits.length >= 12) {
    digits = '0${digits.substring(3)}';
  } else if (digits.length == 9 && !digits.startsWith('0')) {
    digits = '0$digits';
  }
  return digits;
}

bool isValidSudanPhone(String raw) =>
    RegExp(r'^09\d{8}$').hasMatch(normalizePhone(raw));

String normalizeHandle(String raw) {
  var digits = digitsOnly(raw);
  if (digits.startsWith('00')) digits = digits.substring(2);
  if (digits.startsWith('249') && digits.length >= 12) {
    digits = '0${digits.substring(3)}';
  }
  return digits;
}

double? parseAmount(String raw) {
  var text = raw.trim().replaceAll(',', '').replaceAll(' ', '');
  if (text.isEmpty) return null;
  const arabic = '٠١٢٣٤٥٦٧٨٩';
  const persian = '۰۱۲۳۴۵۶۷۸۹';
  final buffer = StringBuffer();
  for (final rune in text.runes) {
    final ch = String.fromCharCode(rune);
    final ai = arabic.indexOf(ch);
    final pi = persian.indexOf(ch);
    if (ai >= 0) {
      buffer.write(ai);
    } else if (pi >= 0) {
      buffer.write(pi);
    } else {
      buffer.write(ch);
    }
  }
  text = buffer.toString();
  return double.tryParse(text);
}

String formatDate(DateTime date) =>
    '${date.day} ${sodaMonthNames[date.month - 1]} ${date.year}';

String formatShortDate(DateTime date) =>
    '${date.day} ${sodaMonthNames[date.month - 1]}';

String formatTime(DateTime date) {
  final hour24 = date.hour;
  final period = hour24 < 12 ? 'ص' : 'م';
  final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
  return '${hour12.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')} $period';
}

String formatFullDateTime(DateTime date) =>
    '${formatDate(date)} • ${formatTime(date)}';

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

String formatRelativeDay(DateTime date) {
  final now = DateTime.now();
  if (_sameDay(date, now)) return 'اليوم';
  final yesterday = now.subtract(const Duration(days: 1));
  if (_sameDay(date, yesterday)) return 'أمس';
  return formatDate(date);
}

String initialsOf(String name) {
  final parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .toList();
  if (parts.isEmpty) return 'س';
  if (parts.length == 1) {
    return parts.first.substring(0, 1);
  }
  return '${parts.first.substring(0, 1)}${parts[1].substring(0, 1)}';
}

int stableHash(String value, {int seed = 0x811c9dc5}) {
  var hash = seed & 0xFFFFFFFF;
  for (final code in value.codeUnits) {
    hash ^= code;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  return hash;
}

String firstNameOf(String name) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) return '';
  return trimmed.split(RegExp(r'\s+')).first;
}

String txCategoryLabel(TxCategory category) {
  return switch (category) {
    TxCategory.transfer => 'تحويل',
    TxCategory.received => 'تحويل وارد',
    TxCategory.deposit => 'إيداع',
    TxCategory.bill => 'فاتورة',
    TxCategory.airtime => 'شحن رصيد',
    TxCategory.salary => 'راتب',
    TxCategory.groceries => 'مشتريات',
    TxCategory.dining => 'مطاعم',
    TxCategory.other => 'أخرى',
  };
}

String receiptListTitle(Receipt receipt) {
  return switch (receipt.type) {
    ReceiptType.transfer =>
      receipt.direction == TxDirection.incoming ? 'تحويل مستلم' : 'تحويل صادر',
    ReceiptType.deposit => 'إيداع فوري',
    ReceiptType.bill => 'سداد فاتورة',
    ReceiptType.airtime => 'شحن رصيد',
  };
}

String receiptHeroTitle(Receipt receipt) {
  return switch (receipt.type) {
    ReceiptType.transfer => receipt.direction == TxDirection.incoming
        ? 'تم استلام التحويل'
        : 'تم التحويل بنجاح',
    ReceiptType.deposit => 'تم الإيداع بنجاح',
    ReceiptType.bill => 'تم سداد الفاتورة',
    ReceiptType.airtime => 'تم شحن الرصيد',
  };
}

void hapticTap() {
  HapticFeedback.selectionClick();
}

void hapticSoft() {
  HapticFeedback.lightImpact();
}

void hapticConfirm() {
  HapticFeedback.mediumImpact();
}

void hapticError() {
  HapticFeedback.vibrate();
}
