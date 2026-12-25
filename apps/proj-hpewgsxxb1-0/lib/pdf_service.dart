import 'dart:typed_data';

import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:unorm_dart/unorm_dart.dart' as unorm;

class PdfExtractionException implements Exception {
  const PdfExtractionException(this.message);

  final String message;

  @override
  String toString() => message;
}

class PdfExtractionResult {
  const PdfExtractionResult({
    required this.title,
    required this.author,
    required this.pages,
  });

  final String title;
  final String author;
  final List<String> pages;

  int get pageCount => pages.length;
}

final RegExp _digitsOnly = RegExp(r'^[\d\u0660-\u0669\u06F0-\u06F9]+$');
final RegExp _whitespace = RegExp(r'\s+');
final RegExp _controlCharacters =
    RegExp(r'[\u0000-\u0008\u000B\u000C\u000E-\u001F\uFEFF]');
final RegExp _sentenceBoundary = RegExp(r'(?<=[.!؟?…])\s+');
final RegExp _sentenceEnd = RegExp(r'[.!؟?…]$');

Future<PdfExtractionResult> extractPdf(
  Uint8List bytes, {
  void Function(int done, int total)? onProgress,
}) async {
  if (bytes.isEmpty) {
    throw const PdfExtractionException(
      'الملف فارغ. اختر ملف PDF يحتوي على صفحات نصية.',
    );
  }

  PdfDocument? document;
  try {
    try {
      document = PdfDocument(inputBytes: bytes);
    } catch (_) {
      throw const PdfExtractionException(
        'تعذّر فتح هذا الملف. تأكد من أنه ملف PDF سليم ثم أعد المحاولة.',
      );
    }

    final total = document.pages.count;
    if (total <= 0) {
      throw const PdfExtractionException(
        'هذا الملف لا يحتوي على صفحات يمكن قراءتها.',
      );
    }

    final info = document.documentInformation;
    final title = _cleanMetadata(info.title);
    final author = _cleanMetadata(info.author);

    final extractor = PdfTextExtractor(document);
    final pages = <String>[];
    var pagesWithText = 0;

    for (var index = 0; index < total; index++) {
      String raw = '';
      try {
        raw = extractor.extractText(
          startPageIndex: index,
          endPageIndex: index,
        );
      } catch (_) {
        raw = '';
      }
      final clean = normalizeExtractedText(raw);
      if (clean.isNotEmpty) {
        pagesWithText++;
      }
      pages.add(clean);
      onProgress?.call(index + 1, total);
      await Future<void>.delayed(Duration.zero);
    }

    if (pagesWithText == 0) {
      throw const PdfExtractionException(
        'لم نعثر على نص قابل للاستخراج في هذا الملف. قد يكون ملفًا مصوّرًا يحتاج إلى التعرف على الحروف.',
      );
    }

    return PdfExtractionResult(title: title, author: author, pages: pages);
  } on PdfExtractionException {
    rethrow;
  } catch (_) {
    throw const PdfExtractionException(
      'تعذّر تحويل هذا الملف. تأكد من أنه ملف PDF سليم ثم أعد المحاولة.',
    );
  } finally {
    document?.dispose();
  }
}

String _cleanMetadata(String value) {
  final cleaned = unorm
      .nfkc(value)
      .replaceAll(_controlCharacters, '')
      .replaceAll(_whitespace, ' ')
      .trim();
  if (cleaned.length > 120) {
    return cleaned.substring(0, 120).trim();
  }
  return cleaned;
}

String normalizeExtractedText(String raw) {
  final prepared = unorm
      .nfkc(raw)
      .replaceAll('\r\n', '\n')
      .replaceAll('\r', '\n')
      .replaceAll('\u0640', '')
      .replaceAll(_controlCharacters, '');

  final lines = prepared
      .split('\n')
      .map((line) => line.replaceAll(_whitespace, ' ').trim())
      .where((line) => line.isNotEmpty)
      .toList();

  while (lines.length > 1 && _digitsOnly.hasMatch(lines.first)) {
    lines.removeAt(0);
  }
  while (lines.length > 1 && _digitsOnly.hasMatch(lines.last)) {
    lines.removeAt(lines.length - 1);
  }
  if (lines.isEmpty) {
    return '';
  }

  final singleWordLines =
      lines.where((line) => !line.contains(' ')).length / lines.length;

  if (singleWordLines >= 0.55) {
    final joined = lines
        .expand((line) => line.split(' '))
        .where((word) => word.isNotEmpty)
        .join(' ');
    return _groupIntoParagraphs(joined);
  }

  final buffer = StringBuffer();
  for (var index = 0; index < lines.length; index++) {
    buffer.write(lines[index]);
    if (index < lines.length - 1) {
      buffer.write(_sentenceEnd.hasMatch(lines[index]) ? '\n\n' : ' ');
    }
  }
  return buffer.toString().trim();
}

String _groupIntoParagraphs(String text) {
  final sentences = text
      .split(_sentenceBoundary)
      .map((sentence) => sentence.trim())
      .where((sentence) => sentence.isNotEmpty)
      .toList();
  if (sentences.isEmpty) {
    return '';
  }

  final paragraphs = <String>[];
  final current = <String>[];
  var length = 0;

  for (final sentence in sentences) {
    current.add(sentence);
    length += sentence.length;
    final enough = current.length >= 2 && length >= 200;
    if (enough || current.length >= 3) {
      paragraphs.add(current.join(' '));
      current.clear();
      length = 0;
    }
  }

  if (current.isNotEmpty) {
    final isShortClosing = current.length == 1 &&
        current.first.length < 110 &&
        _sentenceEnd.hasMatch(current.first);
    if (paragraphs.isNotEmpty && !isShortClosing) {
      paragraphs[paragraphs.length - 1] =
          '${paragraphs.last} ${current.join(' ')}';
    } else {
      paragraphs.add(current.join(' '));
    }
  }

  return paragraphs.join('\n\n');
}
