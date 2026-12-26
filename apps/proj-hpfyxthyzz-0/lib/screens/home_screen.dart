import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controller.dart';
import '../formatters.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets.dart';
import 'reader_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.onGoToSources,
  });

  final AppController controller;
  final VoidCallback onGoToSources;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  NewsCategory? _category;

  Future<void> _refresh() async {
    HapticFeedback.lightImpact();
    await widget.controller.refresh();
  }

  void _openArticle(Article article) {
    HapticFeedback.selectionClick();
    openReader(context, widget.controller, article);
  }

  void _openInterests() {
    HapticFeedback.selectionClick();
    showInterestsSheet(context, widget.controller);
  }

  void _selectCategory(NewsCategory? category) {
    setState(() => _category = category);
  }

  List<Article> _pickBrief(List<Article> candidates, int count) {
    final List<Article> picked = <Article>[];
    final Set<String> usedIds = <String>{};
    final Set<String> usedSources = <String>{};
    final Set<NewsCategory> usedCategories = <NewsCategory>{};

    void pass({required bool freshCategory}) {
      for (final Article article in candidates) {
        if (picked.length >= count) return;
        if (usedIds.contains(article.id)) continue;
        if (usedSources.contains(article.sourceId)) continue;
        if (freshCategory && usedCategories.contains(article.category))
          continue;
        picked.add(article);
        usedIds.add(article.id);
        usedSources.add(article.sourceId);
        usedCategories.add(article.category);
      }
    }

    pass(freshCategory: true);
    pass(freshCategory: false);
    for (final Article article in candidates) {
      if (picked.length >= count) break;
      if (usedIds.contains(article.id)) continue;
      picked.add(article);
      usedIds.add(article.id);
    }
    return picked;
  }

  @override
  Widget build(BuildContext context) {
    final AppController controller = widget.controller;
    final MujazPalette palette = MujazPalette.of(context);
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final List<Article> allArticles = controller.visibleArticles();
    final List<Article> articles = _category == null
        ? allArticles
        : controller.visibleArticles(category: _category);
    final bool noSources = controller.enabledSourceCount == 0;

    Widget body;
    if (noSources) {
      body = _stateScroll(
        StateView(
          icon: Icons.explore_outlined,
          title: 'لا توجد مصادر مفعّلة',
          message:
              'فعّل مصدرًا واحدًا على الأقل لتظهر لك الأخبار من جديد. يمكنك الاختيار من صفحة المصادر.',
          actionLabel: 'اذهب إلى المصادر',
          actionIcon: Icons.explore_rounded,
          onAction: widget.onGoToSources,
        ),
      );
    } else if (controller.isLoading && allArticles.isEmpty) {
      body = RefreshIndicator(
        onRefresh: _refresh,
        color: palette.primary,
        backgroundColor: palette.surface,
        child: const CustomScrollView(
          physics: AlwaysScrollableScrollPhysics(),
          slivers: <Widget>[
            SliverToBoxAdapter(child: HomeSkeleton()),
          ],
        ),
      );
    } else if (controller.error != null && allArticles.isEmpty) {
      body = _stateScroll(
        StateView(
          icon: Icons.cloud_off_rounded,
          title: 'تعذّر جلب الأخبار',
          message:
              'تأكد من اتصالك بالإنترنت ثم أعد المحاولة. قصصك المحفوظة في أمان.',
          actionLabel: 'أعد المحاولة',
          actionIcon: Icons.refresh_rounded,
          onAction: _refresh,
          tint: palette.error,
        ),
      );
    } else if (allArticles.isEmpty) {
      body = _stateScroll(
        StateView(
          icon: Icons.inbox_rounded,
          title: 'لا توجد أخبار الآن',
          message:
              'المصادر مفعّلة، لكن لم تصل قصص جديدة بعد. جرّب التحديث بعد قليل.',
          actionLabel: 'أعد المحاولة',
          actionIcon: Icons.refresh_rounded,
          onAction: _refresh,
        ),
      );
    } else {
      body = RefreshIndicator(
        onRefresh: _refresh,
        color: palette.primary,
        backgroundColor: palette.surface,
        child: _buildContent(context, articles, palette, isDark),
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: <Color>[
            palette.accent.withValues(alpha: isDark ? 0.06 : 0.07),
            palette.background.withValues(alpha: 0),
          ],
          stops: const <double>[0, 0.34],
        ),
      ),
      child: ScreenFrame(
        child: Column(
          children: <Widget>[
            _buildBrandBar(context, palette, controller),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }

  Widget _stateScroll(Widget child) {
    return RefreshIndicator(
      onRefresh: _refresh,
      color: MujazPalette.of(context).primary,
      backgroundColor: MujazPalette.of(context).surface,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: <Widget>[
          SliverFillRemaining(
            hasScrollBody: false,
            child: child,
          ),
        ],
      ),
    );
  }

  Widget _buildBrandBar(
      BuildContext context, MujazPalette palette, AppController controller) {
    final TextTheme text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 10, 4),
      child: Row(
        children: <Widget>[
          const MujazLogo(size: 42),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'موجز',
                  style: text.titleLarge?.copyWith(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'خبرك في لمحة',
                  style: text.labelSmall?.copyWith(
                    color: palette.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: controller.isLoading
                ? null
                : () {
                    HapticFeedback.lightImpact();
                    controller.refresh();
                  },
            tooltip: controller.isLoading ? 'جارٍ التحديث' : 'تحديث الأخبار',
            icon: controller.isLoading
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.3,
                      color: palette.primary,
                    ),
                  )
                : const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    List<Article> articles,
    MujazPalette palette,
    bool isDark,
  ) {
    final AppController controller = widget.controller;
    final TextTheme text = Theme.of(context).textTheme;
    final DateTime now = DateTime.now();
    final bool morning = now.hour < 12;
    final int failedCount = controller.failedEnabledSources.length;

    final Article? hero = articles.isNotEmpty ? articles.first : null;
    final List<Article> picks =
        hero == null ? <Article>[] : _pickBrief(articles.skip(1).toList(), 3);
    final Set<String> pickIds =
        picks.map((Article article) => article.id).toSet();
    final List<Article> rest = hero == null
        ? <Article>[]
        : articles
            .where((Article article) =>
                article.id != hero.id && !pickIds.contains(article.id))
            .toList(growable: false);

    final String statsBase =
        '${storiesCountLabel(articles.length)} من ${sourcesCountLabel(controller.activeSourceCount)}';
    final String stats = controller.lastUpdated == null
        ? statsBase
        : '$statsBase · آخر تحديث ${formatRelative(controller.lastUpdated!)}';

    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: <Widget>[
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(
                      morning
                          ? Icons.wb_sunny_outlined
                          : Icons.nights_stay_outlined,
                      size: 18,
                      color: palette.accent,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      morning ? 'صباح الخير' : 'مساء الخير',
                      style: text.labelMedium?.copyWith(
                        color: palette.accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'موجزك اليوم',
                  style: text.displayLarge?.copyWith(
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    height: 1.22,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  stats,
                  style: text.bodySmall?.copyWith(
                    fontSize: 13,
                    height: 1.6,
                    color: palette.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 14),
                _PersonalizeStrip(
                  controller: controller,
                  palette: palette,
                  onTap: _openInterests,
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: 16, bottom: 14),
            child: CategoryFilterBar(
              selected: _category,
              onSelected: _selectCategory,
            ),
          ),
        ),
        if (failedCount > 0 && !controller.isLoading)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: _PartialFailureBanner(
                text:
                    'تعذّر تحديث ${sourcesCountLabel(failedCount)}، نعرض لك أحدث ما وصلنا.',
              ),
            ),
          ),
        if (hero != null)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: HeroStoryCard(
                article: hero,
                saved: controller.isSaved(hero.id),
                personalized: controller.isPersonalized,
                onTap: () => _openArticle(hero),
                onToggleSave: () => toggleSavedWithFeedback(controller, hero),
              ),
            ),
          ),
        if (picks.isNotEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 20),
              child: QuickBriefBlock(
                articles: picks,
                onTapArticle: _openArticle,
              ),
            ),
          ),
        if (hero == null)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 12),
              child: StateView(
                icon: Icons.filter_alt_off_rounded,
                title: 'لا أخبار في هذا التصنيف الآن',
                message: 'جرّب تصنيفًا آخر، أو اعرض كل الأخبار من جديد.',
                actionLabel: 'اعرض كل الأخبار',
                actionIcon: Icons.select_all_rounded,
                onAction: () => _selectCategory(null),
              ),
            ),
          ),
        if (rest.isNotEmpty) ...<Widget>[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: SectionHeader(
                title: 'أحدث الأخبار',
                countLabel: storiesCountLabel(rest.length),
              ),
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (BuildContext context, int index) {
                final Article article = rest[index];
                return ArticleCard(
                  article: article,
                  saved: controller.isSaved(article.id),
                  onTap: () => _openArticle(article),
                  onToggleSave: () =>
                      toggleSavedWithFeedback(controller, article),
                );
              },
              childCount: rest.length,
            ),
          ),
        ],
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }
}

class _PersonalizeStrip extends StatelessWidget {
  const _PersonalizeStrip({
    required this.controller,
    required this.palette,
    required this.onTap,
  });

  final AppController controller;
  final MujazPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final List<String> interestNames = NewsCategory.values
        .where(controller.interests.contains)
        .map((NewsCategory category) => category.label)
        .toList(growable: false);
    final bool personalized = interestNames.isNotEmpty;
    final String subtitle = personalized
        ? 'أولويتك الآن: ${interestNames.join('، ')}'
        : 'اختر اهتماماتك لتصبح الأخبار أقرب إليك';

    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          color: palette.accentSoft,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: palette.accent.withValues(alpha: 0.22)),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(12, 12, 6, 12),
            child: Row(
              children: <Widget>[
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: palette.surface,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    personalized
                        ? Icons.auto_awesome_rounded
                        : Icons.tune_rounded,
                    size: 21,
                    color: palette.accent,
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'موجز على مقاسك',
                        style: text.titleSmall?.copyWith(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: text.labelSmall?.copyWith(
                          color: palette.onSurfaceVariant,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 2),
                TextButton(
                  onPressed: onTap,
                  child: Text(personalized ? 'عدّل' : 'اختيار'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PartialFailureBanner extends StatelessWidget {
  const _PartialFailureBanner({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final MujazPalette palette = MujazPalette.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: palette.warningSoft,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(Icons.cloud_off_rounded,
                size: 18, color: palette.onWarning),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: textTheme.labelSmall?.copyWith(
                color: palette.onWarning,
                fontWeight: FontWeight.w600,
                height: 1.55,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
