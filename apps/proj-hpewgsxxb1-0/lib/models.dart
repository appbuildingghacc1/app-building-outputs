import 'dart:math' as math;

enum ReadingTone { auto, paper, warm, night }

extension ReadingToneLabel on ReadingTone {
  String get label {
    switch (this) {
      case ReadingTone.auto:
        return 'تلقائي';
      case ReadingTone.paper:
        return 'ورقي';
      case ReadingTone.warm:
        return 'دافئ';
      case ReadingTone.night:
        return 'ليلي';
    }
  }
}

class ReaderDocument {
  ReaderDocument({
    required this.id,
    required this.title,
    required this.author,
    required this.fileName,
    required this.pages,
    required this.addedAt,
    required this.coverIndex,
    this.currentPage = 0,
    this.favorite = false,
    this.finished = false,
  });

  final String id;
  final String title;
  final String author;
  final String fileName;
  final List<String> pages;
  final DateTime addedAt;
  final int coverIndex;

  int currentPage;
  bool favorite;
  bool finished;

  int get pageCount => pages.length;

  double get progress {
    if (pageCount <= 1) {
      return finished ? 1 : 0;
    }
    final furthest = finished ? pageCount - 1 : currentPage;
    return (furthest / (pageCount - 1)).clamp(0.0, 1.0);
  }

  int get wordCount {
    var total = 0;
    for (final page in pages) {
      total += page
          .split(RegExp(r'\s+'))
          .where((word) => word.trim().isNotEmpty)
          .length;
    }
    return total;
  }

  int pageAt(int index) => index.clamp(0, math.max(0, pageCount - 1));
}
