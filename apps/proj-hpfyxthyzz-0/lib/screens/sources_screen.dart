import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controller.dart';
import '../formatters.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets.dart';

class SourcesScreen extends StatelessWidget {
  const SourcesScreen({super.key, required this.controller});

  final AppController controller;

  Future<void> _refresh(BuildContext context) async {
    HapticFeedback.lightImpact();
    await controller.refresh();
  }

  void _toggleInterest(NewsCategory category) {
    HapticFeedback.selectionClick();
    final Set<NewsCategory> next = controller.interests.toSet();
    if (!next.remove(category)) next.add(category);
    controller.setInterests(next);
  }

  void _toggleSource(FeedSource source) {
    HapticFeedback.selectionClick();
    controller.setSourceEnabled(
        source.id, !controller.isSourceEnabled(source.id));
  }

  @override
  Widget build(BuildContext context) {
    final MujazPalette palette = MujazPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final bool allDisabled = controller.enabledSourceCount == 0;

    return ScreenFrame(
      child: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'على مقاسك',
                  style: text.labelMedium?.copyWith(
                    color: palette.accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'المصادر',
                  style: text.displayLarge?.copyWith(
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    height: 1.22,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'اختر اهتماماتك والمصادر التي تطمئن لها، وسنرتّب لك الباقي.',
                  style: text.bodySmall?.copyWith(
                    fontSize: 13.5,
                    height: 1.65,
                    color: palette.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
              children: <Widget>[
                SectionHeader(
                  title: 'اهتماماتك',
                  trailing: controller.interests.isEmpty
                      ? null
                      : TextButton(
                          onPressed: () {
                            HapticFeedback.selectionClick();
                            controller.setInterests(const <NewsCategory>{});
                          },
                          child: const Text('مسح الكل'),
                        ),
                ),
                const SizedBox(height: 4),
                Text(
                  'نتقدّم بها الأخبار في موجزك، ويمكنك تغييرها في أي وقت.',
                  style: text.labelSmall?.copyWith(
                    color: palette.onSurfaceVariant,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: <Widget>[
                    for (final NewsCategory category in NewsCategory.values)
                      InterestPill(
                        category: category,
                        selected: controller.interests.contains(category),
                        onTap: () => _toggleInterest(category),
                      ),
                  ],
                ),
                if (allDisabled) ...<Widget>[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: palette.warningSoft,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Padding(
                          padding: const EdgeInsets.only(top: 1),
                          child: Icon(Icons.info_outline_rounded,
                              size: 19, color: palette.onWarning),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            'كل المصادر غير مفعّلة الآن. شغّل ما تريد لتظهر الأخبار في موجزك من جديد.',
                            style: text.labelSmall?.copyWith(
                              color: palette.onWarning,
                              fontWeight: FontWeight.w600,
                              height: 1.6,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                SectionHeader(
                  title: 'المصادر',
                  countLabel:
                      '${toArabicDigits(controller.enabledSourceCount)} من ${toArabicDigits(controller.sources.length)}',
                  trailing: controller.disabledSourceCount == 0
                      ? null
                      : TextButton(
                          onPressed: () {
                            HapticFeedback.selectionClick();
                            controller.enableAllSources();
                          },
                          child: const Text('تفعيل الكل'),
                        ),
                ),
                const SizedBox(height: 4),
                Text(
                  'أوقف ما لا تريده، وسنكتفي بالباقي.',
                  style: text.labelSmall?.copyWith(
                    color: palette.onSurfaceVariant,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 14),
                for (final NewsCategory category in NewsCategory.values)
                  ..._buildGroup(context, category),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: palette.background,
              border: Border(top: BorderSide(color: palette.outlineVariant)),
            ),
            child: SafeArea(
              top: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                    child: SizedBox(
                      width: double.infinity,
                      child: allDisabled
                          ? FilledButton.icon(
                              onPressed: () {
                                HapticFeedback.selectionClick();
                                controller.enableAllSources();
                              },
                              icon: const Icon(Icons.check_circle_rounded,
                                  size: 20),
                              label: const Text('تشغيل كل المصادر'),
                            )
                          : FilledButton.icon(
                              onPressed: controller.isLoading
                                  ? null
                                  : () => _refresh(context),
                              icon: controller.isLoading
                                  ? SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.2,
                                        color: palette.onSurfaceVariant,
                                      ),
                                    )
                                  : const Icon(Icons.refresh_rounded, size: 20),
                              label: Text(controller.isLoading
                                  ? 'جارٍ تحديث الأخبار'
                                  : 'حدّث الأخبار الآن'),
                            ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildGroup(BuildContext context, NewsCategory category) {
    final List<FeedSource> group = controller.sources
        .where((FeedSource source) => source.category == category)
        .toList(growable: false);
    if (group.isEmpty) return const <Widget>[];
    final Widget header = Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 10),
      child: Row(
        children: <Widget>[
          CategoryBadge(category: category),
          const SizedBox(width: 10),
          const Expanded(child: Divider()),
        ],
      ),
    );
    return <Widget>[
      header,
      for (final FeedSource source in group)
        _SourceTile(
          source: source,
          controller: controller,
          onToggle: () => _toggleSource(source),
        ),
    ];
  }
}

class _SourceTile extends StatelessWidget {
  const _SourceTile({
    required this.source,
    required this.controller,
    required this.onToggle,
  });

  final FeedSource source;
  final AppController controller;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final MujazPalette palette = MujazPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final bool enabled = controller.isSourceEnabled(source.id);
    final bool failed = controller.sourceFailed(source.id);
    final int count = controller.sourceArticleCount(source.id);

    final String status;
    if (failed) {
      status = 'تعذّر التحديث الآن';
    } else if (controller.isLoading && count == 0) {
      status = 'جارٍ التحديث';
    } else if (count == 0) {
      status = 'لا توجد قصص الآن';
    } else {
      status = storiesCountLabel(count);
    }
    final String subtitle = enabled ? status : 'غير مفعّل · $status';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onToggle,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 6, 10),
            child: Row(
              children: <Widget>[
                Opacity(
                  opacity: enabled ? 1 : 0.55,
                  child: SourceEmblem(
                    monogram: source.monogram,
                    category: source.category,
                    size: 44,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        source.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          height: 1.4,
                          color: enabled
                              ? palette.onSurface
                              : palette.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.labelSmall?.copyWith(
                          color: failed && enabled
                              ? palette.error
                              : palette.onSurfaceVariant,
                          fontWeight: failed && enabled
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Switch(
                  value: enabled,
                  onChanged: (_) => onToggle(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
