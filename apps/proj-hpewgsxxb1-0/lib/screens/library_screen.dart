import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../formatting.dart';
import '../models.dart';
import '../theme.dart';

enum _LibraryFilter { all, reading, finished, favorites }

extension on _LibraryFilter {
  String get label {
    switch (this) {
      case _LibraryFilter.all:
        return 'الكل';
      case _LibraryFilter.reading:
        return 'قيد القراءة';
      case _LibraryFilter.finished:
        return 'مكتملة';
      case _LibraryFilter.favorites:
        return 'المفضلة';
    }
  }
}

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({
    super.key,
    required this.state,
    required this.onOpenReader,
  });

  final ReaderState state;
  final ValueChanged<String> onOpenReader;

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  _LibraryFilter _filter = _LibraryFilter.all;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ReaderDocument> _filteredDocuments(List<ReaderDocument> documents) {
    final query = _query.trim().toLowerCase();
    return documents.where((document) {
      final matchesQuery = query.isEmpty ||
          document.title.toLowerCase().contains(query) ||
          document.author.toLowerCase().contains(query) ||
          document.fileName.toLowerCase().contains(query);
      if (!matchesQuery) {
        return false;
      }
      switch (_filter) {
        case _LibraryFilter.all:
          return true;
        case _LibraryFilter.reading:
          return !document.finished;
        case _LibraryFilter.finished:
          return document.finished;
        case _LibraryFilter.favorites:
          return document.favorite;
      }
    }).toList();
  }

  Future<void> _handleImport() async {
    final result = await widget.state.importFromPicker();
    if (!mounted) {
      return;
    }
    if (result.isSuccess && result.document != null) {
      _openConverted(result.document!);
    }
  }

  Future<void> _handleRetryImport() async {
    final result = await widget.state.retryImport();
    if (!mounted) {
      return;
    }
    if (result.isSuccess && result.document != null) {
      _openConverted(result.document!);
    }
  }

  void _openConverted(ReaderDocument document) {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('تم تحويل الملف إلى نص مريح، نتمنى لك قراءة ممتعة'),
        ),
      );
    widget.onOpenReader(document.id);
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _filter = _LibraryFilter.all;
    });
  }

  void _showAbout() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final scheme = Theme.of(dialogContext).colorScheme;
        return AlertDialog(
          scrollable: true,
          icon: Icon(Icons.auto_stories_rounded, color: scheme.primary),
          title: const Text('قارئي المريح'),
          content: const Text(
            'تطبيق يحوّل ملفات PDF إلى نص مريح للقراءة، ويضبط شكل الصفحة على ذوقك.\n\n'
            'يجري تحويل الملفات على جهازك، فلا تُرسل ملفاتك إلى أي مكان.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('حسنًا'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final documents = state.documents;
    final loading = state.isLoadingDemos && documents.isEmpty;
    final demoFailed = !loading && documents.isEmpty && state.demoError != null;
    final empty = !loading && documents.isEmpty && state.demoError == null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('مكتبتي'),
        actions: [
          IconButton(
            tooltip: 'عن التطبيق',
            onPressed: _showAbout,
            icon: const Icon(Icons.info_outline_rounded),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: CustomScrollView(
          key: const PageStorageKey<String>('library-scroll'),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: <Widget>[
            const SliverPadding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
              sliver: SliverToBoxAdapter(child: _LibraryGreeting()),
            ),
            if (loading)
              ..._loadingSlivers()
            else if (demoFailed)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _CalmEmptyState(
                  icon: Icons.cloud_off_rounded,
                  title: 'تعذّر تجهيز المكتبة',
                  body: 'حدث شيء غير متوقع أثناء تجهيز النماذج التجريبية. '
                      'يمكنك المحاولة مرة أخرى.',
                  action: FilledButton.icon(
                    onPressed: () => state.loadDemoLibrary(force: true),
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('إعادة المحاولة'),
                  ),
                ),
              )
            else if (empty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _CalmEmptyState(
                  icon: Icons.auto_stories_outlined,
                  title: 'مكتبتك بانتظار أول ملف',
                  body: 'أضف ملف PDF وسنحوّله إلى نص مريح للقراءة، '
                      'دون الحاجة إلى اتصال بالإنترنت.',
                  action: FilledButton.icon(
                    onPressed: _handleImport,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('أضف ملف PDF'),
                  ),
                ),
              )
            else
              ..._contentSlivers(context, state, documents),
          ],
        ),
      ),
    );
  }

  List<Widget> _loadingSlivers() {
    return <Widget>[
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        sliver: SliverToBoxAdapter(
          child: Semantics(
            label: 'جارٍ تجهيز المكتبة',
            child: Column(
              children: <Widget>[
                const _SkeletonBox(height: 214, radius: 24),
                const SizedBox(height: 16),
                for (var index = 0; index < 3; index++) ...<Widget>[
                  const _SkeletonDocumentCard(),
                  if (index < 2) const SizedBox(height: 12),
                ],
              ],
            ),
          ),
        ),
      ),
    ];
  }

  List<Widget> _contentSlivers(
    BuildContext context,
    ReaderState state,
    List<ReaderDocument> documents,
  ) {
    final visible = _filteredDocuments(documents);
    final hasActiveFilter =
        _query.trim().isNotEmpty || _filter != _LibraryFilter.all;
    final importError = state.importError;

    return <Widget>[
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        sliver: SliverToBoxAdapter(
          child: _HeroCard(
            documentCount: documents.length,
            pageCount: state.totalPages,
            progress: state.overallProgress,
            onImport: _handleImport,
          ),
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
        sliver: SliverToBoxAdapter(
          child: TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              hintText: 'ابحث عن ملف أو مؤلف',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'مسح البحث',
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                      icon: const Icon(Icons.close_rounded),
                    ),
            ),
          ),
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.only(top: 12),
        sliver: SliverToBoxAdapter(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: <Widget>[
                for (final filter in _LibraryFilter.values) ...<Widget>[
                  _FilterPill(
                    label: '${filter.label} (${_countFor(filter, documents)})',
                    selected: _filter == filter,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _filter = filter);
                    },
                  ),
                  if (filter != _LibraryFilter.values.last)
                    const SizedBox(width: 8),
                ],
              ],
            ),
          ),
        ),
      ),
      if (importError != null)
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          sliver: SliverToBoxAdapter(
            child: _ImportErrorCard(
              message: importError,
              onRetry: _handleRetryImport,
              onDismiss: state.dismissImportError,
            ),
          ),
        ),
      if (visible.isEmpty)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 24),
            child: _CalmEmptyState(
              icon: Icons.search_off_rounded,
              title: 'لا توجد ملفات مطابقة',
              body: hasActiveFilter
                  ? 'جرّب كلمة بحث أخرى، أو اعرض كل ملفات مكتبتك من جديد.'
                  : 'أضف ملف PDF جديدًا ليظهر هنا.',
              action: hasActiveFilter
                  ? OutlinedButton.icon(
                      onPressed: _clearFilters,
                      icon: const Icon(Icons.filter_alt_off_rounded),
                      label: const Text('عرض كل الملفات'),
                    )
                  : FilledButton.icon(
                      onPressed: _handleImport,
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('أضف ملف PDF'),
                    ),
            ),
          ),
        )
      else
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final document = visible[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _DocumentCard(
                    document: document,
                    onOpen: () => widget.onOpenReader(document.id),
                    onToggleFavorite: () {
                      HapticFeedback.selectionClick();
                      state.toggleFavorite(document.id);
                    },
                  ),
                );
              },
              childCount: visible.length,
            ),
          ),
        ),
      const SliverPadding(
        padding: EdgeInsets.fromLTRB(16, 8, 16, 28),
        sliver: SliverToBoxAdapter(child: _PrivacyNote()),
      ),
    ];
  }

  int _countFor(_LibraryFilter filter, List<ReaderDocument> documents) {
    switch (filter) {
      case _LibraryFilter.all:
        return documents.length;
      case _LibraryFilter.reading:
        return documents.where((document) => !document.finished).length;
      case _LibraryFilter.finished:
        return documents.where((document) => document.finished).length;
      case _LibraryFilter.favorites:
        return documents.where((document) => document.favorite).length;
    }
  }
}

class _LibraryGreeting extends StatelessWidget {
  const _LibraryGreeting();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'قارئي المريح',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text('ماذا تقرأ اليوم؟', style: theme.textTheme.headlineMedium),
            ],
          ),
        ),
        const SizedBox(width: 12),
        ExcludeSemantics(
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.auto_stories_rounded,
              color: scheme.onPrimaryContainer,
              size: 28,
            ),
          ),
        ),
      ],
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.documentCount,
    required this.pageCount,
    required this.progress,
    required this.onImport,
  });

  final int documentCount;
  final int pageCount;
  final double progress;
  final VoidCallback onImport;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final percent = (progress * 100).round();

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: ColoredBox(
        color: scheme.surfaceContainerHigh,
        child: Stack(
          children: <Widget>[
            Positioned(
              top: -46,
              left: -34,
              child: ExcludeSemantics(
                child: Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: scheme.primary.withValues(alpha: 0.08),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      ExcludeSemantics(
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: scheme.primaryContainer,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(
                            Icons.auto_awesome_rounded,
                            color: scheme.onPrimaryContainer,
                            size: 24,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'اقرأ على مهل، كما تحب',
                              style: theme.textTheme.titleLarge,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'حوّل ملفات PDF إلى نص مريح، واضبط القراءة على ذوقك.',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _StatTile(
                          value: '$documentCount',
                          label: 'ملفات',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _StatTile(
                          value: '$pageCount',
                          label: 'صفحة',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _StatTile(
                          value: '$percent%',
                          label: 'تقدّمك',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: onImport,
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('أضف ملف PDF'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: <Widget>[
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      labelStyle: theme.textTheme.labelLarge?.copyWith(
        color: selected ? scheme.onSecondaryContainer : scheme.onSurfaceVariant,
        fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
      ),
    );
  }
}

class _DocumentCard extends StatelessWidget {
  const _DocumentCard({
    required this.document,
    required this.onOpen,
    required this.onToggleFavorite,
  });

  final ReaderDocument document;
  final VoidCallback onOpen;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Material(
      color: scheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _DocCover(
                coverIndex: document.coverIndex,
                pageCount: document.pageCount,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 7),
                            child: Text(
                              document.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: document.favorite
                              ? 'إزالة من المفضلة'
                              : 'أضف إلى المفضلة',
                          onPressed: onToggleFavorite,
                          icon: Icon(
                            document.favorite
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            color: document.favorite
                                ? scheme.primary
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      document.author,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: <Widget>[
                        _MetaChip(
                          icon: Icons.menu_book_rounded,
                          label: pagesArabic(document.pageCount),
                        ),
                        _MetaChip(
                          icon: Icons.schedule_rounded,
                          label: relativeArabic(document.addedAt),
                        ),
                        if (document.finished)
                          _MetaChip(
                            icon: Icons.check_circle_rounded,
                            label: 'مكتمل',
                            foreground: successForeground(theme.brightness),
                            background: successContainer(theme.brightness),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(99),
                            child: LinearProgressIndicator(
                              value: document.progress,
                              minHeight: 6,
                              backgroundColor: scheme.surfaceContainerHighest,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${(document.progress * 100).round()}%',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DocCover extends StatelessWidget {
  const _DocCover({required this.coverIndex, required this.pageCount});

  final int coverIndex;
  final int pageCount;

  static const List<List<Color>> _palettes = <List<Color>>[
    <Color>[Color(0xFF0F766E), Color(0xFF115E59)],
    <Color>[Color(0xFF4338CA), Color(0xFF312E81)],
    <Color>[Color(0xFFBE185D), Color(0xFF831843)],
    <Color>[Color(0xFFB45309), Color(0xFF78350F)],
  ];

  @override
  Widget build(BuildContext context) {
    final colors = _palettes[coverIndex % _palettes.length];
    return ExcludeSemantics(
      child: MediaQuery.withNoTextScaling(
        child: Container(
          width: 64,
          height: 96,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: colors,
            ),
          ),
          child: Stack(
            children: <Widget>[
              Positioned(
                top: -18,
                left: -18,
                child: Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.13),
                  ),
                ),
              ),
              Positioned(
                bottom: -24,
                right: -12,
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.10),
                  ),
                ),
              ),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(
                      Icons.auto_stories_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.20),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'PDF',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({
    required this.icon,
    required this.label,
    this.foreground,
    this.background,
  });

  final IconData icon;
  final String label;
  final Color? foreground;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final fg = foreground ?? scheme.onSurfaceVariant;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: background ?? scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: fg,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _ImportErrorCard extends StatelessWidget {
  const _ImportErrorCard({
    required this.message,
    required this.onRetry,
    required this.onDismiss,
  });

  final String message;
  final VoidCallback onRetry;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Icon(
                  Icons.error_outline_rounded,
                  color: scheme.onErrorContainer,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    message,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onErrorContainer,
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'إخفاء',
                onPressed: onDismiss,
                icon: Icon(
                  Icons.close_rounded,
                  color: scheme.onErrorContainer,
                ),
              ),
            ],
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: onRetry,
              style: TextButton.styleFrom(
                foregroundColor: scheme.onErrorContainer,
              ),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('إعادة المحاولة'),
            ),
          ),
        ],
      ),
    );
  }
}

class _CalmEmptyState extends StatelessWidget {
  const _CalmEmptyState({
    required this.icon,
    required this.title,
    required this.body,
    required this.action,
  });

  final IconData icon;
  final String title;
  final String body;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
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
                  icon,
                  size: 40,
                  color: scheme.onSecondaryContainer,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              body,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            action,
          ],
        ),
      ),
    );
  }
}

class _PrivacyNote extends StatelessWidget {
  const _PrivacyNote();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Icon(Icons.lock_outline_rounded, size: 16, color: color),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            'ملفاتك تبقى على جهازك',
            textAlign: TextAlign.center,
            style: theme.textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _SkeletonBox extends StatelessWidget {
  const _SkeletonBox({required this.height, required this.radius});

  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

class _SkeletonBar extends StatelessWidget {
  const _SkeletonBar({required this.width, required this.height});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(99),
      ),
    );
  }
}

class _SkeletonDocumentCard extends StatelessWidget {
  const _SkeletonDocumentCard();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 64,
            height: 96,
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SizedBox(height: 6),
                _SkeletonBar(width: 150, height: 18),
                SizedBox(height: 10),
                _SkeletonBar(width: 96, height: 12),
                SizedBox(height: 16),
                _SkeletonBar(width: 180, height: 24),
                SizedBox(height: 16),
                _SkeletonBar(width: double.infinity, height: 8),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
