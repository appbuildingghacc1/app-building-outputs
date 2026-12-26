import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';

import 'controller.dart';
import 'formatters.dart';
import 'models.dart';
import 'theme.dart';

class ScreenFrame extends StatelessWidget {
  const ScreenFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: SizedBox(
            width: double.infinity,
            height: double.infinity,
            child: child,
          ),
        ),
      ),
    );
  }
}

void toggleSavedWithFeedback(AppController controller, Article article) {
  final bool nowSaved = controller.toggleSaved(article);
  if (nowSaved) {
    HapticFeedback.mediumImpact();
  } else {
    HapticFeedback.selectionClick();
  }
}

class MujazLogo extends StatelessWidget {
  const MujazLogo({super.key, this.size = 42});

  final double size;

  @override
  Widget build(BuildContext context) {
    final MujazPalette palette = MujazPalette.of(context);
    final double radius = size * 0.34;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: <Color>[palette.heroStart, palette.heroEnd],
        ),
        borderRadius: BorderRadius.circular(radius),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: palette.heroEnd.withValues(alpha: 0.22),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Stack(
        children: <Widget>[
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _bar(size * 0.46, size * 0.085, palette.onHero),
                SizedBox(height: size * 0.075),
                _bar(size * 0.34, size * 0.085,
                    palette.onHero.withValues(alpha: 0.88)),
                SizedBox(height: size * 0.075),
                _bar(size * 0.22, size * 0.085,
                    palette.onHero.withValues(alpha: 0.72)),
              ],
            ),
          ),
          Positioned(
            left: size * 0.19,
            bottom: size * 0.19,
            child: Container(
              width: size * 0.14,
              height: size * 0.14,
              decoration: BoxDecoration(
                color: palette.heroAccent,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bar(double width, double height, Color color) {
    return Container(
      width: width,
      height: height < 3 ? 3 : height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}

class SourceEmblem extends StatelessWidget {
  const SourceEmblem({
    super.key,
    required this.monogram,
    required this.category,
    this.size = 40,
    this.onHero = false,
  });

  final String monogram;
  final NewsCategory category;
  final double size;
  final bool onHero;

  @override
  Widget build(BuildContext context) {
    final MujazPalette palette = MujazPalette.of(context);
    final CategoryStyle style = CategoryStyle.of(context, category);
    final Color background =
        onHero ? palette.onHero.withValues(alpha: 0.16) : style.background;
    final Color foreground = onHero ? palette.onHero : style.foreground;
    final double fontSize = size * 0.42;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(size * 0.34),
        border: onHero
            ? Border.all(color: palette.onHero.withValues(alpha: 0.22))
            : null,
      ),
      child: Text(
        monogram,
        maxLines: 1,
        style: TextStyle(
          color: foreground,
          fontSize: fontSize < 10 ? 10 : fontSize,
          fontWeight: FontWeight.w800,
          height: 1.05,
        ),
      ),
    );
  }
}

class CategoryArt extends StatelessWidget {
  const CategoryArt({
    super.key,
    required this.category,
    this.size = 88,
    this.radius = 20,
  });

  final NewsCategory category;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final CategoryStyle style = CategoryStyle.of(context, category);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: style.background,
        borderRadius: BorderRadius.circular(radius),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: <Widget>[
          Positioned(
            top: -size * 0.2,
            left: -size * 0.2,
            child: Container(
              width: size * 0.68,
              height: size * 0.68,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: style.foreground.withValues(alpha: 0.14),
                  width: 2,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -size * 0.16,
            right: -size * 0.12,
            child: Container(
              width: size * 0.5,
              height: size * 0.5,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: style.foreground.withValues(alpha: 0.07),
              ),
            ),
          ),
          Center(
            child: Icon(
              style.icon,
              size: math.max(26, size * 0.4),
              color: style.foreground,
            ),
          ),
        ],
      ),
    );
  }
}

class CategoryBadge extends StatelessWidget {
  const CategoryBadge({super.key, required this.category});

  final NewsCategory category;

  @override
  Widget build(BuildContext context) {
    final CategoryStyle style = CategoryStyle.of(context, category);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: style.background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(style.icon, size: 14, color: style.foreground),
          const SizedBox(width: 5),
          Text(
            category.label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              height: 1.2,
              color: style.foreground,
            ),
          ),
        ],
      ),
    );
  }
}

class _PillShell extends StatelessWidget {
  const _PillShell({
    required this.label,
    required this.icon,
    required this.selected,
    required this.background,
    required this.foreground,
    required this.borderColor,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final Color background;
  final Color foreground;
  final Color borderColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: borderColor, width: 1.2),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(icon, size: 17, color: foreground),
                    const SizedBox(width: 6),
                    Text(
                      label,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight:
                            selected ? FontWeight.w800 : FontWeight.w600,
                        height: 1.25,
                        color: foreground,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class FilterPill extends StatelessWidget {
  const FilterPill({
    super.key,
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final MujazPalette palette = MujazPalette.of(context);
    return _PillShell(
      label: label,
      icon: selected ? Icons.check_rounded : icon,
      selected: selected,
      background: selected ? palette.primary : palette.surface,
      foreground: selected ? palette.onPrimary : palette.onSurface,
      borderColor: selected ? palette.primary : palette.outlineVariant,
      onTap: onTap,
    );
  }
}

class InterestPill extends StatelessWidget {
  const InterestPill({
    super.key,
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final NewsCategory category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final MujazPalette palette = MujazPalette.of(context);
    final CategoryStyle style = CategoryStyle.of(context, category);
    return _PillShell(
      label: category.label,
      icon: selected ? Icons.check_rounded : style.icon,
      selected: selected,
      background: selected ? palette.primaryContainer : palette.surface,
      foreground: selected ? palette.onPrimaryContainer : palette.onSurface,
      borderColor: selected ? palette.primary : palette.outlineVariant,
      onTap: onTap,
    );
  }
}

class CategoryFilterBar extends StatelessWidget {
  const CategoryFilterBar({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final NewsCategory? selected;
  final ValueChanged<NewsCategory?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: <Widget>[
          FilterPill(
            label: 'كل الأخبار',
            icon: Icons.select_all_rounded,
            selected: selected == null,
            onTap: () {
              if (selected == null) return;
              HapticFeedback.selectionClick();
              onSelected(null);
            },
          ),
          for (final NewsCategory category in NewsCategory.values) ...<Widget>[
            const SizedBox(width: 8),
            FilterPill(
              label: category.label,
              icon: CategoryStyle.of(context, category).icon,
              selected: selected == category,
              onTap: () {
                if (selected == category) return;
                HapticFeedback.selectionClick();
                onSelected(category);
              },
            ),
          ],
        ],
      ),
    );
  }
}

class SpringyBookmarkIcon extends StatefulWidget {
  const SpringyBookmarkIcon({
    super.key,
    required this.saved,
    required this.color,
    required this.activeColor,
    this.size = 22,
  });

  final bool saved;
  final Color color;
  final Color activeColor;
  final double size;

  @override
  State<SpringyBookmarkIcon> createState() => _SpringyBookmarkIconState();
}

class _SpringyBookmarkIconState extends State<SpringyBookmarkIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController.unbounded(
    vsync: this,
    value: 1,
  );

  @override
  void didUpdateWidget(covariant SpringyBookmarkIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.saved == widget.saved) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
      return;
    }
    _controller.value = 0.72;
    _controller.animateWith(
      SpringSimulation(AppMotion.snappy, 0.72, 1.0, 0.0),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    return ScaleTransition(
      scale: _controller,
      child: AnimatedSwitcher(
        duration: reduceMotion ? Duration.zero : AppMotion.quick,
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        child: Icon(
          widget.saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
          key: ValueKey<bool>(widget.saved),
          size: widget.size,
          color: widget.saved ? widget.activeColor : widget.color,
        ),
      ),
    );
  }
}

class SaveIconButton extends StatelessWidget {
  const SaveIconButton({
    super.key,
    required this.saved,
    required this.onPressed,
    this.onHero = false,
    this.iconSize = 22,
  });

  final bool saved;
  final VoidCallback onPressed;
  final bool onHero;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final MujazPalette palette = MujazPalette.of(context);
    final String label = saved ? 'إزالة من المحفوظات' : 'احفظ للقراءة لاحقًا';
    return Semantics(
      button: true,
      selected: saved,
      label: label,
      child: Tooltip(
        message: label,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              width: 48,
              height: 48,
              child: Center(
                child: SpringyBookmarkIcon(
                  saved: saved,
                  size: iconSize,
                  color: onHero ? palette.onHero : palette.onSurfaceVariant,
                  activeColor: onHero ? palette.heroAccent : palette.accent,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DecorativeRing extends StatelessWidget {
  const _DecorativeRing({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 26),
      ),
    );
  }
}

class _HeroBadge extends StatelessWidget {
  const _HeroBadge({
    required this.icon,
    required this.label,
    required this.background,
    required this.foreground,
  });

  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 14, color: foreground),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              height: 1.2,
              color: foreground,
            ),
          ),
        ],
      ),
    );
  }
}

class HeroStoryCard extends StatelessWidget {
  const HeroStoryCard({
    super.key,
    required this.article,
    required this.saved,
    required this.personalized,
    required this.onTap,
    required this.onToggleSave,
  });

  final Article article;
  final bool saved;
  final bool personalized;
  final VoidCallback onTap;
  final VoidCallback onToggleSave;

  @override
  Widget build(BuildContext context) {
    final MujazPalette palette = MujazPalette.of(context);
    final CategoryStyle style = CategoryStyle.of(context, article.category);
    final TextTheme text = Theme.of(context).textTheme;
    final double shadowAlpha =
        Theme.of(context).brightness == Brightness.dark ? 0.3 : 0.22;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: palette.heroEnd.withValues(alpha: shadowAlpha),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Material(
          color: palette.heroStart,
          child: Ink(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: <Color>[palette.heroStart, palette.heroEnd],
              ),
            ),
            child: InkWell(
              onTap: onTap,
              child: Stack(
                children: <Widget>[
                  Positioned(
                    top: 4,
                    left: -28,
                    child: Transform.rotate(
                      angle: -0.16,
                      child: Icon(
                        style.icon,
                        size: 196,
                        color: palette.onHero.withValues(alpha: 0.07),
                      ),
                    ),
                  ),
                  Positioned(
                    left: -86,
                    bottom: -96,
                    child: _DecorativeRing(
                      size: 236,
                      color: palette.onHero.withValues(alpha: 0.06),
                    ),
                  ),
                  Positioned(
                    right: -64,
                    top: -76,
                    child: _DecorativeRing(
                      size: 188,
                      color: palette.heroAccent.withValues(alpha: 0.12),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Expanded(
                              child: Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: <Widget>[
                                  _HeroBadge(
                                    icon: style.icon,
                                    label: article.category.label,
                                    background: palette.onHero,
                                    foreground: palette.heroEnd,
                                  ),
                                  if (personalized)
                                    _HeroBadge(
                                      icon: Icons.auto_awesome_rounded,
                                      label: 'مختارة لك',
                                      background: palette.heroAccent,
                                      foreground: palette.onHeroAccent,
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            SaveIconButton(
                              saved: saved,
                              onPressed: onToggleSave,
                              onHero: true,
                              iconSize: 24,
                            ),
                          ],
                        ),
                        const SizedBox(height: 26),
                        Text(
                          article.title,
                          maxLines: 4,
                          overflow: TextOverflow.ellipsis,
                          style: text.displaySmall?.copyWith(
                            color: palette.onHero,
                            fontSize: 26,
                            height: 1.38,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (article.summary.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 10),
                          Text(
                            article.summary,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: text.bodyMedium?.copyWith(
                              color: palette.onHeroMuted,
                              height: 1.65,
                            ),
                          ),
                        ],
                        const SizedBox(height: 18),
                        Row(
                          children: <Widget>[
                            SourceEmblem(
                              monogram: article.sourceMonogram,
                              category: article.category,
                              size: 28,
                              onHero: true,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${article.sourceName} · ${formatRelative(article.publishedAt)}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: text.labelSmall?.copyWith(
                                  color: palette.onHeroMuted,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: palette.heroAccent,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Text(
                                    'اقرأ',
                                    style: TextStyle(
                                      color: palette.onHeroAccent,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                      height: 1.2,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 17,
                                    color: palette.onHeroAccent,
                                  ),
                                ],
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
        ),
      ),
    );
  }
}

class ArticleCard extends StatelessWidget {
  const ArticleCard({
    super.key,
    required this.article,
    required this.saved,
    required this.onTap,
    required this.onToggleSave,
  });

  final Article article;
  final bool saved;
  final VoidCallback onTap;
  final VoidCallback onToggleSave;

  @override
  Widget build(BuildContext context) {
    final MujazPalette palette = MujazPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: palette.outlineVariant),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: palette.cardShadow.withValues(alpha: isDark ? 0.28 : 0.06),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    CategoryArt(
                        category: article.category, size: 84, radius: 18),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            article.title,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: text.titleMedium?.copyWith(
                              fontSize: 16,
                              height: 1.42,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: 50),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: <Widget>[
                                SourceEmblem(
                                  monogram: article.sourceMonogram,
                                  category: article.category,
                                  size: 24,
                                ),
                                const SizedBox(width: 7),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        article.sourceName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: text.labelSmall?.copyWith(
                                          color: palette.onSurface,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 1),
                                      Text(
                                        '${article.category.label} · ${formatRelative(article.publishedAt)}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: text.labelSmall,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              PositionedDirectional(
                end: 2,
                bottom: 2,
                child: SaveIconButton(saved: saved, onPressed: onToggleSave),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.trailing,
    this.countLabel,
  });

  final String title;
  final Widget? trailing;
  final String? countLabel;

  @override
  Widget build(BuildContext context) {
    final MujazPalette palette = MujazPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    return Row(
      children: <Widget>[
        Flexible(
          child: Text(
            title,
            style: text.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        if (countLabel != null) ...<Widget>[
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: palette.surfaceVariant,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              countLabel!,
              style: text.labelSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ],
        if (trailing != null) ...<Widget>[
          const Spacer(),
          trailing!,
        ],
      ],
    );
  }
}

class QuickBriefBlock extends StatelessWidget {
  const QuickBriefBlock({
    super.key,
    required this.articles,
    required this.onTapArticle,
  });

  final List<Article> articles;
  final ValueChanged<Article> onTapArticle;

  @override
  Widget build(BuildContext context) {
    if (articles.isEmpty) return const SizedBox.shrink();
    final MujazPalette palette = MujazPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    const List<String> numerals = <String>['١', '٢', '٣'];
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: palette.outlineVariant),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: palette.cardShadow.withValues(alpha: isDark ? 0.28 : 0.06),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SectionHeader(
              title: 'في سطور',
              countLabel: storiesCountLabel(articles.length),
            ),
            const SizedBox(height: 4),
            for (int i = 0; i < articles.length; i++) ...<Widget>[
              if (i > 0) Divider(height: 1, color: palette.outlineVariant),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => onTapArticle(articles[i]),
                  borderRadius: BorderRadius.circular(14),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Container(
                          width: 34,
                          height: 34,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: palette.accentSoft,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            numerals[i % numerals.length],
                            style: text.titleMedium?.copyWith(
                              color: palette.accent,
                              fontWeight: FontWeight.w800,
                              height: 1,
                            ),
                          ),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                articles[i].title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: text.titleSmall?.copyWith(
                                  fontSize: 15.5,
                                  height: 1.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${articles[i].sourceName} · ${articles[i].category.label} · ${formatRelative(articles[i].publishedAt)}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: text.labelSmall,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        Padding(
                          padding: const EdgeInsets.only(top: 5),
                          child: Icon(
                            Icons.arrow_forward_rounded,
                            size: 18,
                            color: palette.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class StateView extends StatelessWidget {
  const StateView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.actionIcon,
    required this.onAction,
    this.tint,
  });

  final IconData icon;
  final String title;
  final String message;
  final String actionLabel;
  final IconData actionIcon;
  final VoidCallback onAction;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final MujazPalette palette = MujazPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final Color accent = tint ?? palette.primary;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SizedBox(
              width: 116,
              height: 116,
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  Container(
                    width: 116,
                    height: 116,
                    decoration: BoxDecoration(
                      color: palette.accentSoft,
                      shape: BoxShape.circle,
                    ),
                  ),
                  Positioned(
                    top: 6,
                    right: 10,
                    child: Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        color: palette.heroAccent,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 14,
                    left: 8,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.4),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Icon(icon, size: 48, color: accent),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              textAlign: TextAlign.center,
              style: text.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 340),
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: text.bodyMedium?.copyWith(
                  color: palette.onSurfaceVariant,
                  height: 1.7,
                ),
              ),
            ),
            const SizedBox(height: 26),
            FilledButton.icon(
              onPressed: onAction,
              icon: Icon(actionIcon, size: 20),
              label: Text(actionLabel),
            ),
          ],
        ),
      ),
    );
  }
}

class HomeSkeleton extends StatelessWidget {
  const HomeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final MujazPalette palette = MujazPalette.of(context);
    final Color block = palette.surfaceVariant;
    final Color blockSoft = palette.outlineVariant.withValues(alpha: 0.7);
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);

    Widget bar(
        {double width = double.infinity,
        double height = 14,
        double radius = 8}) {
      return Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: block,
          borderRadius: BorderRadius.circular(radius),
        ),
      );
    }

    final Widget content = Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          bar(width: 104, height: 26, radius: 10),
          const SizedBox(height: 12),
          bar(width: 220, height: 34, radius: 12),
          const SizedBox(height: 10),
          bar(width: 250, height: 14),
          const SizedBox(height: 22),
          Container(
            height: 78,
            decoration: BoxDecoration(
              color: blockSoft,
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              bar(width: 96, height: 48, radius: 24),
              const SizedBox(width: 8),
              bar(width: 72, height: 48, radius: 24),
              const SizedBox(width: 8),
              bar(width: 84, height: 48, radius: 24),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            height: 286,
            decoration: BoxDecoration(
              color: block,
              borderRadius: BorderRadius.circular(28),
            ),
          ),
          const SizedBox(height: 22),
          Container(
            height: 204,
            decoration: BoxDecoration(
              color: blockSoft,
              borderRadius: BorderRadius.circular(24),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: <Widget>[
              bar(width: 120, height: 22, radius: 9),
              const Spacer(),
              bar(width: 44, height: 22, radius: 9),
            ],
          ),
          const SizedBox(height: 16),
          for (int i = 0; i < 3; i++) ...<Widget>[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: palette.outlineVariant),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      color: block,
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        bar(height: 15),
                        const SizedBox(height: 8),
                        bar(height: 15),
                        const SizedBox(height: 8),
                        bar(width: 130, height: 15),
                        const SizedBox(height: 14),
                        bar(width: 110, height: 11),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );

    if (reduceMotion) return content;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.55, end: 1),
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOut,
      builder: (BuildContext context, double value, Widget? child) {
        return Opacity(opacity: value, child: child);
      },
      child: content,
    );
  }
}

class NavItemData {
  const NavItemData({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
}

class TactileNavBar extends StatelessWidget {
  const TactileNavBar({
    super.key,
    required this.items,
    required this.index,
    required this.onSelected,
    required this.savedCount,
  });

  final List<NavItemData> items;
  final int index;
  final ValueChanged<int> onSelected;
  final int savedCount;

  @override
  Widget build(BuildContext context) {
    final MujazPalette palette = MujazPalette.of(context);
    return Material(
      color: palette.surface,
      elevation: 3,
      shadowColor: palette.cardShadow.withValues(alpha: 0.35),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28),
        side: BorderSide(color: palette.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Row(
          children: <Widget>[
            for (int i = 0; i < items.length; i++)
              Expanded(
                child: _NavTab(
                  data: items[i],
                  selected: index == i,
                  badgeCount: i == 2 ? savedCount : 0,
                  onTap: () => onSelected(i),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NavTab extends StatelessWidget {
  const _NavTab({
    required this.data,
    required this.selected,
    required this.badgeCount,
    required this.onTap,
  });

  final NavItemData data;
  final bool selected;
  final int badgeCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final MujazPalette palette = MujazPalette.of(context);
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final String semanticsLabel = badgeCount > 0
        ? '${data.label}، ${savedCountLabel(badgeCount)}'
        : data.label;
    final Widget badge = Container(
      constraints: const BoxConstraints(minWidth: 18),
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
      decoration: BoxDecoration(
        color: palette.accent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        badgeCount > 99 ? '٩٩+' : toArabicDigits(badgeCount),
        textAlign: TextAlign.center,
        style: TextStyle(
          color: palette.onAccent,
          fontSize: 10,
          fontWeight: FontWeight.w800,
          height: 1.5,
        ),
      ),
    );

    return Semantics(
      button: true,
      selected: selected,
      label: semanticsLabel,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: AnimatedContainer(
            duration: reduceMotion ? Duration.zero : AppMotion.standard,
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            decoration: BoxDecoration(
              color: selected ? palette.primaryContainer : Colors.transparent,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Stack(
                  clipBehavior: Clip.none,
                  children: <Widget>[
                    Icon(
                      selected ? data.activeIcon : data.icon,
                      size: 24,
                      color: selected
                          ? palette.onPrimaryContainer
                          : palette.onSurfaceVariant,
                    ),
                    if (badgeCount > 0)
                      PositionedDirectional(
                        top: -7,
                        start: -18,
                        child: TweenAnimationBuilder<double>(
                          key: ValueKey<int>(badgeCount),
                          tween: Tween<double>(begin: 0.6, end: 1),
                          duration:
                              reduceMotion ? Duration.zero : AppMotion.standard,
                          curve: Curves.easeOutBack,
                          builder: (BuildContext context, double scale,
                              Widget? child) {
                            return Transform.scale(scale: scale, child: child);
                          },
                          child: badge,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  data.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    height: 1.3,
                    color: selected
                        ? palette.onPrimaryContainer
                        : palette.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> showInterestsSheet(
    BuildContext context, AppController controller) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (BuildContext sheetContext) =>
        _InterestsSheet(controller: controller),
  );
}

class _InterestsSheet extends StatefulWidget {
  const _InterestsSheet({required this.controller});

  final AppController controller;

  @override
  State<_InterestsSheet> createState() => _InterestsSheetState();
}

class _InterestsSheetState extends State<_InterestsSheet> {
  late Set<NewsCategory> _selected = widget.controller.interests.toSet();

  @override
  Widget build(BuildContext context) {
    final MujazPalette palette = MujazPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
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
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    'ما الذي يهمك؟',
                    style: text.headlineMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
                if (_selected.isNotEmpty)
                  TextButton(
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      setState(_selected.clear);
                    },
                    child: const Text('مسح الاختيار'),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'اختر ما يهمك، وسنرتّب لك الموجز كله على مقاسك. بدون اختيار نعرض لك كل الأخبار.',
              style: text.bodyMedium?.copyWith(
                color: palette.onSurfaceVariant,
                height: 1.7,
              ),
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: <Widget>[
                for (final NewsCategory category in NewsCategory.values)
                  InterestPill(
                    category: category,
                    selected: _selected.contains(category),
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() {
                        if (!_selected.remove(category))
                          _selected.add(category);
                      });
                    },
                  ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () {
                  HapticFeedback.selectionClick();
                  widget.controller.setInterests(_selected);
                  Navigator.of(context).pop();
                },
                icon: const Icon(Icons.check_rounded, size: 20),
                label: const Text('تم، رتّب موجزي'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
