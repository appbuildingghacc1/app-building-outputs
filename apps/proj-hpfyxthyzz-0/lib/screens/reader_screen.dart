import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../controller.dart';
import '../formatters.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets.dart';

void openReader(
    BuildContext context, AppController controller, Article article) {
  final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
  Navigator.of(context).push<void>(
    PageRouteBuilder<void>(
      transitionDuration: reduceMotion ? Duration.zero : AppMotion.slow,
      reverseTransitionDuration:
          reduceMotion ? Duration.zero : AppMotion.standard,
      pageBuilder: (BuildContext context, Animation<double> animation,
          Animation<double> secondaryAnimation) {
        return ReaderScreen(controller: controller, article: article);
      },
      transitionsBuilder: (
        BuildContext context,
        Animation<double> animation,
        Animation<double> secondaryAnimation,
        Widget child,
      ) {
        if (reduceMotion) return child;
        final Animation<double> curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.035),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    ),
  );
}

class ReaderScreen extends StatefulWidget {
  const ReaderScreen({
    super.key,
    required this.controller,
    required this.article,
  });

  final AppController controller;
  final Article article;

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  double _progress = 0;
  bool _opening = false;

  bool _onScroll(ScrollNotification notification) {
    if (notification.depth != 0) return false;
    final ScrollMetrics metrics = notification.metrics;
    if (metrics.maxScrollExtent <= 0) return false;
    final double next =
        (metrics.pixels / metrics.maxScrollExtent).clamp(0.0, 1.0).toDouble();
    if ((next - _progress).abs() >= 0.004) {
      setState(() => _progress = next);
    }
    return false;
  }

  Future<void> _showFontSheet() async {
    HapticFeedback.selectionClick();
    await showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext context) =>
          _FontSheet(controller: widget.controller),
    );
  }

  void _showOpenError() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تعذّر فتح المقال في المتصفح. حاول مرة أخرى.'),
      ),
    );
  }

  Future<void> _openOriginal() async {
    if (_opening) return;
    final Uri? uri = Uri.tryParse(widget.article.link);
    if (uri == null ||
        !uri.hasScheme ||
        (uri.scheme != 'https' && uri.scheme != 'http')) {
      _showOpenError();
      return;
    }
    HapticFeedback.lightImpact();
    setState(() => _opening = true);
    bool launched = false;
    try {
      launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      launched = false;
    }
    if (!mounted) return;
    setState(() => _opening = false);
    if (!launched) _showOpenError();
  }

  @override
  Widget build(BuildContext context) {
    final AppController controller = widget.controller;
    final Article article = widget.article;
    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, Widget? child) {
        final MujazPalette palette = MujazPalette.of(context);
        final bool saved = controller.isSaved(article.id);
        final double fontScale = controller.fontScale;
        final String summary = article.summary.trim();
        final String bodyRaw = article.body.trim();
        final bool distinctBody = bodyRaw.isNotEmpty &&
            summary.isNotEmpty &&
            bodyRaw != summary &&
            bodyRaw.length > summary.length + 40;
        final String fallbackBody =
            'لا يتوفر ملخص نصي لهذه القصة في خلاصة المصدر. يمكنك فتح المقال الأصلي لقراءتها كاملة.';
        final String bodyText = distinctBody
            ? bodyRaw
            : (bodyRaw.isNotEmpty
                ? bodyRaw
                : (summary.isNotEmpty ? summary : fallbackBody));

        return Scaffold(
          backgroundColor: palette.background,
          body: SafeArea(
            bottom: false,
            child: Column(
              children: <Widget>[
                _ReaderTopBar(
                  onBack: () => Navigator.of(context).maybePop(),
                  onFont: _showFontSheet,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: LinearProgressIndicator(
                      value: _progress,
                      minHeight: 3,
                      color: palette.accent,
                      backgroundColor: palette.outlineVariant,
                    ),
                  ),
                ),
                Expanded(
                  child: NotificationListener<ScrollNotification>(
                    onNotification: _onScroll,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 700),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(20, 22, 20, 30),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Wrap(
                                  spacing: 10,
                                  runSpacing: 6,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: <Widget>[
                                    CategoryBadge(category: article.category),
                                    Text(
                                      formatRelative(article.publishedAt),
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall
                                          ?.copyWith(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  article.title,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineLarge
                                      ?.copyWith(
                                        fontSize: 30,
                                        height: 1.4,
                                        fontWeight: FontWeight.w800,
                                      ),
                                ),
                                const SizedBox(height: 18),
                                _ReaderByline(article: article),
                                const SizedBox(height: 18),
                                Container(
                                  width: 46,
                                  height: 4,
                                  decoration: BoxDecoration(
                                    color: palette.accent,
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                                const SizedBox(height: 18),
                                if (distinctBody) ...<Widget>[
                                  _ReaderLead(
                                      text: summary, fontScale: fontScale),
                                  const SizedBox(height: 18),
                                ],
                                Text(
                                  bodyText,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyLarge
                                      ?.copyWith(
                                        fontSize: 18 * fontScale,
                                        height: 1.9,
                                        color: palette.onSurface,
                                        fontWeight: FontWeight.w400,
                                      ),
                                ),
                                const SizedBox(height: 28),
                                Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: <Widget>[
                                      Icon(Icons.auto_awesome_rounded,
                                          size: 20, color: palette.accent),
                                      const SizedBox(height: 6),
                                      Text(
                                        'انتهى الموجز',
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelSmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                              color: palette.onSurfaceVariant,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 20),
                                const _ReaderSourceNote(),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                _ReaderBottomBar(
                  saved: saved,
                  opening: _opening,
                  onToggleSave: () =>
                      toggleSavedWithFeedback(controller, article),
                  onOpenOriginal: _openOriginal,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ReaderTopBar extends StatelessWidget {
  const _ReaderTopBar({required this.onBack, required this.onFont});

  final VoidCallback onBack;
  final VoidCallback onFont;

  @override
  Widget build(BuildContext context) {
    final MujazPalette palette = MujazPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 4, 10, 4),
          child: Row(
            children: <Widget>[
              IconButton(
                onPressed: onBack,
                tooltip: 'رجوع',
                icon: Icon(Icons.arrow_back_rounded, color: palette.onSurface),
              ),
              Expanded(
                child: Text(
                  'قراءة هادئة',
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleMedium
                      ?.copyWith(fontSize: 15.5, fontWeight: FontWeight.w700),
                ),
              ),
              TextButton.icon(
                onPressed: onFont,
                icon: const Icon(Icons.format_size_rounded, size: 19),
                label: const Text('الخط'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReaderByline extends StatelessWidget {
  const _ReaderByline({required this.article});

  final Article article;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final MujazPalette palette = MujazPalette.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        SourceEmblem(
          monogram: article.sourceMonogram,
          category: article.category,
          size: 42,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                article.sourceName,
                style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 2),
              Text(
                '${formatFullDate(article.publishedAt)} · ${readingTimeLabel(article.readingMinutes)}',
                style: text.labelSmall?.copyWith(
                  color: palette.onSurfaceVariant,
                  height: 1.55,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ReaderLead extends StatelessWidget {
  const _ReaderLead({required this.text, required this.fontScale});

  final String text;
  final double fontScale;

  @override
  Widget build(BuildContext context) {
    final MujazPalette palette = MujazPalette.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: palette.accentSoft,
        borderRadius: BorderRadius.circular(18),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Container(
              width: 4,
              decoration: BoxDecoration(
                color: palette.accent,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: textTheme.bodyLarge?.copyWith(
                  fontSize: 17 * fontScale,
                  height: 1.85,
                  fontWeight: FontWeight.w700,
                  color: palette.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReaderSourceNote extends StatelessWidget {
  const _ReaderSourceNote();

  @override
  Widget build(BuildContext context) {
    final MujazPalette palette = MujazPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.outlineVariant),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(Icons.info_outline_rounded,
                size: 19, color: palette.primary),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              'هذا ملخص من خلاصة المصدر. افتح المقال الأصلي لقراءة النص كاملًا ومشاهدة الوسائط.',
              style: text.labelSmall?.copyWith(
                color: palette.onSurfaceVariant,
                height: 1.6,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReaderBottomBar extends StatelessWidget {
  const _ReaderBottomBar({
    required this.saved,
    required this.opening,
    required this.onToggleSave,
    required this.onOpenOriginal,
  });

  final bool saved;
  final bool opening;
  final VoidCallback onToggleSave;
  final VoidCallback onOpenOriginal;

  @override
  Widget build(BuildContext context) {
    final MujazPalette palette = MujazPalette.of(context);
    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border(top: BorderSide(color: palette.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: onToggleSave,
                      style: OutlinedButton.styleFrom(
                        backgroundColor:
                            saved ? palette.primaryContainer : palette.surface,
                        foregroundColor: saved
                            ? palette.onPrimaryContainer
                            : palette.primary,
                        side: BorderSide(
                          color: saved ? Colors.transparent : palette.outline,
                        ),
                      ),
                      icon: SpringyBookmarkIcon(
                        saved: saved,
                        size: 21,
                        color: saved
                            ? palette.onPrimaryContainer
                            : palette.primary,
                        activeColor: palette.onPrimaryContainer,
                      ),
                      label: Text(
                          saved ? 'محفوظ في قائمتك' : 'احفظ للقراءة لاحقًا'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: opening ? null : onOpenOriginal,
                      icon: opening
                          ? SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: palette.onPrimary,
                              ),
                            )
                          : const Icon(Icons.open_in_new_rounded, size: 20),
                      label: const Text('افتح المقال كاملًا'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FontSheet extends StatelessWidget {
  const _FontSheet({required this.controller});

  final AppController controller;

  void _step(double delta) {
    HapticFeedback.selectionClick();
    controller.setFontScale(controller.fontScale + delta);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, Widget? child) {
        final MujazPalette palette = MujazPalette.of(context);
        final TextTheme text = Theme.of(context).textTheme;
        final double scale = controller.fontScale;
        final int percent = (scale * 100).round();
        return SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              20,
              4,
              20,
              16 + MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'حجم الخط',
                  style: text.headlineMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                Text(
                  'اختر الحجم الأكثر راحة لعينيك، وسنتذكره لك في كل مرة.',
                  style: text.bodyMedium?.copyWith(
                    color: palette.onSurfaceVariant,
                    height: 1.7,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: palette.accentSoft,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'هكذا ستقرأ قصصك في موجز. جرّب الحجم الذي يريح عينيك.',
                    style: text.bodyLarge?.copyWith(
                      fontSize: 18 * scale,
                      height: 1.85,
                      color: palette.onSurface,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: scale > 0.9 ? () => _step(-0.1) : null,
                        icon: const Icon(Icons.remove_rounded, size: 20),
                        label: const Text('أصغر'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: scale < 1.5 ? () => _step(0.1) : null,
                        icon: const Icon(Icons.add_rounded, size: 20),
                        label: const Text('أكبر'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Center(
                  child: Text(
                    'الحجم الحالي: ${toArabicDigits(percent)}٪',
                    style:
                        text.labelSmall?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
                if (scale != 1.0)
                  Center(
                    child: TextButton(
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        controller.setFontScale(1.0);
                      },
                      child: const Text('إعادة الحجم المعتاد'),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
