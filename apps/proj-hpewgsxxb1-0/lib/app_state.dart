import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'demo_pdfs.dart';
import 'models.dart';
import 'pdf_service.dart';
import 'theme.dart';

enum ImportStatus { success, cancelled, failed }

class ImportResult {
  const ImportResult._(this.status, [this.document]);

  const ImportResult.success(ReaderDocument document)
      : this._(ImportStatus.success, document);

  const ImportResult.cancelled() : this._(ImportStatus.cancelled);

  const ImportResult.failed() : this._(ImportStatus.failed);

  final ImportStatus status;
  final ReaderDocument? document;

  bool get isSuccess => status == ImportStatus.success;
}

class _RetryPayload {
  const _RetryPayload(this.bytes, this.fileName);

  final Uint8List bytes;
  final String fileName;
}

class _DemoSpec {
  const _DemoSpec({
    required this.id,
    required this.bytes,
    required this.fallbackTitle,
    required this.fallbackAuthor,
    required this.addedAt,
    required this.coverIndex,
    required this.currentPage,
    required this.favorite,
    required this.finished,
  });

  final String id;
  final Uint8List bytes;
  final String fallbackTitle;
  final String fallbackAuthor;
  final DateTime addedAt;
  final int coverIndex;
  final int currentPage;
  final bool favorite;
  final bool finished;
}

class ReaderState extends ChangeNotifier {
  final List<ReaderDocument> _documents = <ReaderDocument>[];
  String? _selectedId;

  int _accentIndex = 0;
  ReadingTone _readingTone = ReadingTone.auto;
  double _fontSize = kDefaultFontSize;
  double _lineHeight = kDefaultLineHeight;

  bool _loadingDemos = false;
  bool _demosLoaded = false;
  String? _demoError;

  bool _importing = false;
  double _importProgress = 0;
  String _importStage = '';
  String? _importError;
  _RetryPayload? _retryPayload;

  bool _disposed = false;

  List<ReaderDocument> get documents => List.unmodifiable(_documents);

  String? get selectedId => _selectedId;

  ReaderDocument? get selectedDocument {
    final id = _selectedId;
    if (id == null) {
      return null;
    }
    for (final document in _documents) {
      if (document.id == id) {
        return document;
      }
    }
    return null;
  }

  int get accentIndex => _accentIndex;

  Color get accentColor => kAppAccents[_accentIndex].color;

  ReadingTone get readingTone => _readingTone;

  double get fontSize => _fontSize;

  double get lineHeight => _lineHeight;

  bool get isLoadingDemos => _loadingDemos;

  bool get demosLoaded => _demosLoaded;

  String? get demoError => _demoError;

  bool get isImporting => _importing;

  double get importProgress => _importProgress;

  String get importStage => _importStage;

  String? get importError => _importError;

  int get totalPages =>
      _documents.fold(0, (total, document) => total + document.pageCount);

  int get finishedCount =>
      _documents.where((document) => document.finished).length;

  double get overallProgress {
    if (_documents.isEmpty) {
      return 0;
    }
    final total = _documents.fold<double>(
      0,
      (sum, document) => sum + document.progress,
    );
    return total / _documents.length;
  }

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  Future<void> loadDemoLibrary({bool force = false}) async {
    if (_loadingDemos || (_demosLoaded && !force)) {
      return;
    }
    _loadingDemos = true;
    _demoError = null;
    if (force) {
      _documents.removeWhere((document) => document.id.startsWith('demo-'));
      if (_selectedId != null &&
          !_documents.any((document) => document.id == _selectedId)) {
        _selectedId = _documents.isEmpty ? null : _documents.first.id;
      }
    }
    _notify();

    final now = DateTime.now();
    final specs = <_DemoSpec>[
      _DemoSpec(
        id: 'demo-1',
        bytes: demoPdfOne,
        fallbackTitle: 'رسالة في القراءة الهادئة',
        fallbackAuthor: 'قارئي المريح',
        addedAt: now.subtract(const Duration(hours: 2)),
        coverIndex: 0,
        currentPage: 1,
        favorite: false,
        finished: false,
      ),
      _DemoSpec(
        id: 'demo-2',
        bytes: demoPdfTwo,
        fallbackTitle: 'عادات صغيرة تصنع قراءة كبيرة',
        fallbackAuthor: 'مكتبة قارئي',
        addedAt: now.subtract(const Duration(days: 1, hours: 3)),
        coverIndex: 1,
        currentPage: 0,
        favorite: true,
        finished: false,
      ),
      _DemoSpec(
        id: 'demo-3',
        bytes: demoPdfThree,
        fallbackTitle: 'دفتر اقتباسات صغير',
        fallbackAuthor: 'مكتبة قارئي',
        addedAt: now.subtract(const Duration(days: 3)),
        coverIndex: 2,
        currentPage: 1,
        favorite: true,
        finished: true,
      ),
    ];

    try {
      final loaded = <ReaderDocument>[];
      for (final spec in specs) {
        final result = await extractPdf(spec.bytes);
        final pages = result.pages;
        final title =
            result.title.isNotEmpty ? result.title : spec.fallbackTitle;
        final author =
            result.author.isNotEmpty ? result.author : spec.fallbackAuthor;
        final lastPage = pages.length - 1;
        loaded.add(
          ReaderDocument(
            id: spec.id,
            title: title,
            author: author,
            fileName: '${spec.id}.pdf',
            pages: pages,
            addedAt: spec.addedAt,
            coverIndex: spec.coverIndex,
            currentPage: spec.currentPage.clamp(0, lastPage),
            favorite: spec.favorite,
            finished: spec.finished,
          ),
        );
      }
      _documents.addAll(loaded);
      if (_selectedId == null && _documents.isNotEmpty) {
        _selectedId = _documents.first.id;
      }
      _demosLoaded = true;
    } catch (_) {
      _demoError = 'تعذّر تجهيز النماذج التجريبية. حاول مرة أخرى.';
    } finally {
      _loadingDemos = false;
      _notify();
    }
  }

  Future<ImportResult> importFromPicker() async {
    if (_importing) {
      return const ImportResult.cancelled();
    }
    HapticFeedback.selectionClick();
    _importError = null;
    _retryPayload = null;
    _notify();

    PlatformFile? picked;
    try {
      picked = await FilePicker.pickFile(
        dialogTitle: 'اختر ملف PDF',
        type: FileType.custom,
        allowedExtensions: const <String>['pdf'],
      );
    } catch (_) {
      _importError = 'تعذّر فتح منتقي الملفات على هذا الجهاز.';
      _notify();
      return const ImportResult.failed();
    }

    if (picked == null) {
      return const ImportResult.cancelled();
    }

    final name = picked.name;
    if (!name.toLowerCase().endsWith('.pdf')) {
      _importError = 'الرجاء اختيار ملف بصيغة PDF.';
      _notify();
      return const ImportResult.failed();
    }

    Uint8List bytes;
    try {
      bytes = await picked.readAsBytes();
    } catch (_) {
      _importError = 'تعذّر قراءة الملف من الجهاز.';
      _notify();
      return const ImportResult.failed();
    }

    return _importBytes(bytes, name);
  }

  Future<ImportResult> retryImport() async {
    if (_importing) {
      return const ImportResult.cancelled();
    }
    final payload = _retryPayload;
    if (payload == null) {
      return importFromPicker();
    }
    return _importBytes(payload.bytes, payload.fileName);
  }

  Future<ImportResult> _importBytes(Uint8List bytes, String fileName) async {
    _importing = true;
    _importProgress = 0;
    _importStage = 'جارٍ قراءة الملف وتجهيز الصفحات';
    _importError = null;
    _notify();
    HapticFeedback.mediumImpact();

    try {
      final result = await extractPdf(
        bytes,
        onProgress: (done, total) {
          _importProgress = total == 0 ? 0 : done / total;
          _importStage = 'جارٍ تحويل الصفحة $done من $total';
          _notify();
        },
      );
      final rawTitle =
          result.title.isNotEmpty ? result.title : _titleFromFileName(fileName);
      final title = rawTitle.trim().isEmpty ? 'ملف بلا عنوان' : rawTitle.trim();
      final document = ReaderDocument(
        id: 'pdf-${DateTime.now().microsecondsSinceEpoch}',
        title: title,
        author: result.author.isNotEmpty ? result.author : 'ملف مستورد',
        fileName: fileName,
        pages: result.pages,
        addedAt: DateTime.now(),
        coverIndex: _documents.length % 4,
      );
      _documents.insert(0, document);
      _selectedId = document.id;
      _retryPayload = null;
      _importing = false;
      _importProgress = 0;
      _importStage = '';
      _notify();
      HapticFeedback.lightImpact();
      return ImportResult.success(document);
    } on PdfExtractionException catch (error) {
      _importing = false;
      _importProgress = 0;
      _importStage = '';
      _retryPayload = _RetryPayload(bytes, fileName);
      _importError = error.message;
      _notify();
      return const ImportResult.failed();
    } catch (_) {
      _importing = false;
      _importProgress = 0;
      _importStage = '';
      _retryPayload = _RetryPayload(bytes, fileName);
      _importError =
          'تعذّر تحويل هذا الملف. تأكد من أنه ملف PDF سليم ثم أعد المحاولة.';
      _notify();
      return const ImportResult.failed();
    }
  }

  void dismissImportError() {
    if (_importError == null) {
      return;
    }
    _importError = null;
    _retryPayload = null;
    _notify();
  }

  void selectDocument(String id) {
    if (!_documents.any((document) => document.id == id)) {
      return;
    }
    final document = _documents.firstWhere((item) => item.id == id);
    var changed = false;
    if (_selectedId != id) {
      _selectedId = id;
      changed = true;
    }
    if (document.pageCount == 1 && !document.finished) {
      document.finished = true;
      changed = true;
    }
    if (changed) {
      _notify();
    }
  }

  void setPage(String id, int page) {
    for (final document in _documents) {
      if (document.id != id) {
        continue;
      }
      final target = page.clamp(0, document.pageCount - 1);
      var changed = false;
      if (document.currentPage != target) {
        document.currentPage = target;
        changed = true;
      }
      if (target >= document.pageCount - 1 && !document.finished) {
        document.finished = true;
        changed = true;
      }
      if (changed) {
        _notify();
      }
      return;
    }
  }

  void markFinished(String id) {
    for (final document in _documents) {
      if (document.id == id && !document.finished) {
        document.finished = true;
        _notify();
        return;
      }
    }
  }

  void toggleFavorite(String id) {
    for (final document in _documents) {
      if (document.id == id) {
        document.favorite = !document.favorite;
        _notify();
        return;
      }
    }
  }

  void setAccent(int index) {
    if (index < 0 || index >= kAppAccents.length || _accentIndex == index) {
      return;
    }
    _accentIndex = index;
    _notify();
  }

  void setReadingTone(ReadingTone tone) {
    if (_readingTone == tone) {
      return;
    }
    _readingTone = tone;
    _notify();
  }

  void setFontSize(double value) {
    final next = value.clamp(kMinFontSize, kMaxFontSize).toDouble();
    if (_fontSize == next) {
      return;
    }
    _fontSize = next;
    _notify();
  }

  void setLineHeight(double value) {
    final next = value.clamp(kMinLineHeight, kMaxLineHeight).toDouble();
    if (_lineHeight == next) {
      return;
    }
    _lineHeight = next;
    _notify();
  }

  void resetPreferences() {
    if (_accentIndex == 0 &&
        _readingTone == ReadingTone.auto &&
        _fontSize == kDefaultFontSize &&
        _lineHeight == kDefaultLineHeight) {
      return;
    }
    _accentIndex = 0;
    _readingTone = ReadingTone.auto;
    _fontSize = kDefaultFontSize;
    _lineHeight = kDefaultLineHeight;
    _notify();
  }

  String _titleFromFileName(String fileName) {
    final withoutExtension = fileName.replaceFirst(
      RegExp(r'\.pdf$', caseSensitive: false),
      '',
    );
    final spaced = withoutExtension
        .replaceAll(RegExp(r'[_\-]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return spaced.isEmpty ? 'ملف بلا عنوان' : spaced;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
