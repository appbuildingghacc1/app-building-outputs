import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../formatting.dart';
import '../models.dart';
import '../theme.dart';

class ReaderScreen extends StatefulWidget {
  const ReaderScreen({
    super.key,
    required this.state,
    required this.onOpenLibrary,
    required this.onOpenTaste,
  });

  final ReaderState state;
  final VoidCallback onOpenLibrary;
  final VoidCallback onOpenTaste;

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  PageController? _controller;
  String? _controllerDocumentId;

  @override
  void initState() {
    super.initState();
    _createController();
  }

  void _createController() {
    final document = widget.state.selectedDocument;
    if (document == null || document.pageCount == 0) {
      _controller?.dispose();
      _controller = null;
      _controllerDocumentId = null;
      return;
    }
    _controller?.dispose();
    _controllerDocumentId = document.id;
    _controller = PageController(
      initialPage: document.currentPage.clamp(0, document.pageCount - 1),
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void _goToPage(int index) {
    final document = widget.state.selectedDocument;
    final controller = _controller;
    if (document == null ||
        controller == null ||
        index < 0 ||
        index >= document.pageCount ||
        !controller.hasClients) {
      return;
    }
    HapticFeedback.selectionClick();
    controller.animateToPage(
      index,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _copyPage(ReaderDocument document, int pageIndex) async {
    if (pageIndex < 0 || pageIndex >= document.pages.length) {
      return;
    }
    final text = document.pages[pageIndex];
    if (text.trim().isEmpty) {
      return;
    }
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) {
      return;
    }
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('تم نسخ نص الصفحة')),
      );
  }

  void _finishReading(ReaderDocument document) {
    HapticFeedback.mediumImpact();
    widget.state.markFinished(document.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('أحسنت! أتممت قراءة هذا الملف')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final document = state.selectedDocument;
    if (document == null || document.pageCount == 0) {
      return _ReaderEmpty(onOpenLibrary: widget.onOpenLibrary);
    }

    if (_controller == null || _controllerDocumentId != document.id) {
      _createController();
    }

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = resolveReadingPalette(
      tone: state.readingTone,
      brightness: theme.brightness,
      scheme: scheme,
    );
    final pageIndex = document.currentPage.clamp(0, document.pageCount - 1);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          document.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: <Widget>[
          IconButton(
            tooltip: document.favorite ? 'إزالة من المفضلة' : 'أضف إلى المفضلة',
            onPressed: () {
              HapticFeedback.selectionClick();
              state.toggleFavorite(document.id);
            },
            icon: Icon(
              document.favorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color:
                  document.favorite ? scheme.primary : scheme.onSurfaceVariant,
            ),
          ),
          IconButton(
            tooltip: 'اضبط ذوق القراءة',
            onPressed: widget.onOpenTaste,
            icon: const Icon(Icons.tune_rounded),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: <Widget>[
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: document.pageCount,
                allowImplicitScrolling: true,
                onPageChanged: (index) {
                  final wasFinished = document.finished;
                  state.setPage(document.id, index);
                  if (index == document.pageCount - 1 && !wasFinished) {
                    HapticFeedback.mediumImpact();
                  } else {
                    HapticFeedback.selectionClick();
                  }
                },
                itemBuilder: (context, index) {
                  return LayoutBuilder(
                    builder: (context, constraints) {
                      final minHeight =
                          math.max(0.0, constraints.maxHeight - 28);
                      return SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(minHeight: minHeight),
                          child: _ReaderPageCard(
                            document: document,
                            pageIndex: index,
                            palette: palette,
                            fontSize: state.fontSize,
                            lineHeight: state.lineHeight,
                            onCopy: () => _copyPage(document, index),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            _ReaderFooter(
              pageIndex: pageIndex,
              pageCount: document.pageCount,
              onPrevious: pageIndex > 0 ? () => _goToPage(pageIndex - 1) : null,
              onNext: pageIndex < document.pageCount - 1
                  ? () => _goToPage(pageIndex + 1)
                  : null,
              onFinish: pageIndex >= document.pageCount - 1
                  ? () => _finishReading(document)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _ReaderEmpty extends StatelessWidget {
  const _ReaderEmpty({required this.onOpenLibrary});

  final VoidCallback onOpenLibrary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('القراءة')),
      body: SafeArea(
        top: false,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                ExcludeSemantics(
                  child: Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      color: scheme.secondaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.chrome_reader_mode_outlined,
                      size: 40,
                      color: scheme.onSecondaryContainer,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'لا يوجد نص بعد',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  'أضف ملف PDF من المكتبة، وسيظهر النص المستخرج هنا جاهزًا للقراءة على ذوقك.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: onOpenLibrary,
                  icon: const Icon(Icons.local_library_rounded),
                  label: const Text('اذهب إلى المكتبة'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ReaderPageCard extends StatelessWidget {
  const _ReaderPageCard({
    required this.document,
    required this.pageIndex,
    required this.palette,
    required this.fontSize,
    required this.lineHeight,
    required this.onCopy,
  });

  final ReaderDocument document;
  final int pageIndex;
  final ReadingPalette palette;
  final double fontSize;
  final double lineHeight;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text =
        pageIndex < document.pages.length ? document.pages[pageIndex] : '';
    final words = countWords(text);
    final hasText = words > 0;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: palette.background,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: palette.foreground.withValues(alpha: 0.08),
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: <Widget>[
          Positioned(
            top: -70,
            left: -50,
            child: ExcludeSemantics(
              child: Container(
                width: 190,
                height: 190,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: palette.accent.withValues(alpha: 0.06),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -90,
            right: -70,
            child: ExcludeSemantics(
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: palette.accent.withValues(alpha: 0.04),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 16, 14, 26),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: <Widget>[
                            _ReaderBadge(
                              icon: Icons.article_rounded,
                              label:
                                  'صفحة ${pageIndex + 1} من ${document.pageCount}',
                              palette: palette,
                            ),
                            if (hasText)
                              _ReaderBadge(
                                icon: Icons.schedule_rounded,
                                label: readingTimeArabic(words),
                                palette: palette,
                                subtle: true,
                              ),
                          ],
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'نسخ نص الصفحة',
                      onPressed: hasText ? onCopy : null,
                      icon: const Icon(Icons.copy_rounded),
                      color: palette.muted,
                      disabledColor: palette.muted.withValues(alpha: 0.4),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (hasText)
                  SelectableText(
                    text,
                    textAlign: TextAlign.start,
                    textDirection: TextDirection.rtl,
                    style: TextStyle(
                      color: palette.foreground,
                      fontSize: fontSize,
                      height: lineHeight,
                      fontWeight: FontWeight.w400,
                      letterSpacing: 0.05,
                    ),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 48),
                    child: Column(
                      children: <Widget>[
                        Icon(
                          Icons.notes_rounded,
                          size: 40,
                          color: palette.muted,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'هذه الصفحة لا تحتوي على نص قابل للاستخراج.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: palette.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 28),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Divider(
                        color: palette.foreground.withValues(alpha: 0.12),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        'نهاية الصفحة',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: palette.muted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Divider(
                        color: palette.foreground.withValues(alpha: 0.12),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReaderBadge extends StatelessWidget {
  const _ReaderBadge({
    required this.icon,
    required this.label,
    required this.palette,
    this.subtle = false,
  });

  final IconData icon;
  final String label;
  final ReadingPalette palette;
  final bool subtle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final foreground = subtle ? palette.muted : palette.accent;
    final background = subtle
        ? palette.foreground.withValues(alpha: 0.07)
        : palette.accent.withValues(alpha: 0.12);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 15, color: foreground),
          const SizedBox(width: 5),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReaderFooter extends StatelessWidget {
  const _ReaderFooter({
    required this.pageIndex,
    required this.pageCount,
    required this.onPrevious,
    required this.onNext,
    required this.onFinish,
  });

  final int pageIndex;
  final int pageCount;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final VoidCallback? onFinish;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final position = pageCount == 0 ? 0.0 : (pageIndex + 1) / pageCount;
    final isLast = pageIndex >= pageCount - 1;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(
          top: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: position.clamp(0.0, 1.0),
                        minHeight: 6,
                        backgroundColor: scheme.surfaceContainerHighest,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '${pageIndex + 1} من $pageCount',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onPrevious,
                      icon: const Icon(Icons.arrow_back_rounded),
                      label: const Text('السابق'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: isLast ? onFinish : onNext,
                      icon: Icon(
                        isLast
                            ? Icons.check_rounded
                            : Icons.arrow_forward_rounded,
                      ),
                      label: Text(isLast ? 'تمت القراءة' : 'التالي'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
