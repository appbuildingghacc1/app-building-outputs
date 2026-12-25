import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../models.dart';
import '../theme.dart';

class TasteScreen extends StatelessWidget {
  const TasteScreen({
    super.key,
    required this.state,
    required this.onContinue,
  });

  final ReaderState state;
  final VoidCallback onContinue;

  void _handleReset(BuildContext context) {
    HapticFeedback.selectionClick();
    state.resetPreferences();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('عدنا إلى الذوق الافتراضي')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = resolveReadingPalette(
      tone: state.readingTone,
      brightness: theme.brightness,
      scheme: scheme,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('ذوقك')),
      body: SafeArea(
        top: false,
        child: ListView(
          key: const PageStorageKey<String>('taste-scroll'),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: <Widget>[
            Text(
              'اجعل القراءة على مزاجك',
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'كل تغيير هنا يُطبَّق فورًا على ألوان التطبيق وعلى صفحة القراءة. '
              'الوضع الفاتح والداكن يتبع إعداد جهازك تلقائيًا.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            _SectionCard(
              title: 'لون التطبيق',
              subtitle: 'اختر اللون الذي يريح عينك',
              child: Wrap(
                spacing: 8,
                runSpacing: 10,
                children: <Widget>[
                  for (var index = 0; index < kAppAccents.length; index++)
                    _AccentChoice(
                      accent: kAppAccents[index],
                      selected: index == state.accentIndex,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        state.setAccent(index);
                      },
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _SectionCard(
              title: 'صفحة القراءة',
              subtitle: 'اختر خلفية الصفحة المناسبة لجوّك',
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final itemWidth = (constraints.maxWidth - 12) / 2;
                  return Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: <Widget>[
                      for (final tone in ReadingTone.values)
                        SizedBox(
                          width: itemWidth,
                          child: _ToneChoice(
                            tone: tone,
                            selected: tone == state.readingTone,
                            brightness: theme.brightness,
                            scheme: scheme,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              state.setReadingTone(tone);
                            },
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            _SectionCard(
              title: 'مقاس القراءة',
              subtitle: 'كبّر الخط ووسّع السطور كما يحلو لك',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _SliderHeader(
                    label: 'حجم الخط',
                    value: '${state.fontSize.round()}',
                  ),
                  Slider(
                    value: state.fontSize.clamp(kMinFontSize, kMaxFontSize),
                    min: kMinFontSize,
                    max: kMaxFontSize,
                    divisions: 13,
                    label: '${state.fontSize.round()}',
                    onChanged: state.setFontSize,
                    onChangeEnd: (_) => HapticFeedback.selectionClick(),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        'أصغر',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        'أكبر',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Divider(),
                  const SizedBox(height: 14),
                  _SliderHeader(
                    label: 'تباعد الأسطر',
                    value: '${state.lineHeight.toStringAsFixed(1)}×',
                  ),
                  Slider(
                    value: state.lineHeight.clamp(
                      kMinLineHeight,
                      kMaxLineHeight,
                    ),
                    min: kMinLineHeight,
                    max: kMaxLineHeight,
                    divisions: 8,
                    label: state.lineHeight.toStringAsFixed(1),
                    onChanged: state.setLineHeight,
                    onChangeEnd: (_) => HapticFeedback.selectionClick(),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        'أضيق',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        'أوسع',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _PreviewCard(
              palette: palette,
              fontSize: state.fontSize,
              lineHeight: state.lineHeight,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () {
                  HapticFeedback.mediumImpact();
                  onContinue();
                },
                icon: const Icon(Icons.menu_book_rounded),
                label: const Text('لنبدأ القراءة'),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _handleReset(context),
                icon: const Icon(Icons.restart_alt_rounded),
                label: const Text('إعادة الضبط'),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'تُحفظ اختياراتك أثناء استخدام التطبيق، وتُطبَّق على كل صفحات القراءة.',
              textAlign: TextAlign.center,
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(title, style: theme.textTheme.titleMedium),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: theme.textTheme.labelMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _AccentChoice extends StatelessWidget {
  const _AccentChoice({
    required this.accent,
    required this.selected,
    required this.onTap,
  });

  final AppAccent accent;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: 'لون ${accent.name}',
      child: SizedBox(
        width: 88,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOutCubic,
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: accent.color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected
                            ? scheme.onSurface
                            : scheme.outlineVariant.withValues(alpha: 0.7),
                        width: selected ? 3 : 1,
                      ),
                    ),
                    child: selected
                        ? const Icon(
                            Icons.check_rounded,
                            color: Colors.white,
                            size: 26,
                          )
                        : null,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    accent.name,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color:
                          selected ? scheme.onSurface : scheme.onSurfaceVariant,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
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

class _ToneChoice extends StatelessWidget {
  const _ToneChoice({
    required this.tone,
    required this.selected,
    required this.brightness,
    required this.scheme,
    required this.onTap,
  });

  final ReadingTone tone;
  final bool selected;
  final Brightness brightness;
  final ColorScheme scheme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = resolveReadingPalette(
      tone: tone,
      brightness: brightness,
      scheme: scheme,
    );
    return Semantics(
      button: true,
      selected: selected,
      label: 'خلفية ${tone.label}',
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: palette.background,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected
                ? scheme.primary
                : palette.foreground.withValues(alpha: 0.14),
            width: selected ? 2.5 : 1,
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'نصّ هادئ',
                    style: TextStyle(
                      color: palette.foreground,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: 46,
                    height: 5,
                    decoration: BoxDecoration(
                      color: palette.accent.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    height: 5,
                    decoration: BoxDecoration(
                      color: palette.foreground.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                  const SizedBox(height: 5),
                  FractionallySizedBox(
                    widthFactor: 0.64,
                    child: Container(
                      height: 5,
                      decoration: BoxDecoration(
                        color: palette.foreground.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          tone.label,
                          style: TextStyle(
                            color: palette.foreground,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (selected)
                        Icon(
                          Icons.check_circle_rounded,
                          color: palette.accent,
                          size: 20,
                        ),
                    ],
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

class _SliderHeader extends StatelessWidget {
  const _SliderHeader({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.labelLarge?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: scheme.secondaryContainer,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            value,
            style: theme.textTheme.labelLarge?.copyWith(
              color: scheme.onSecondaryContainer,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}

class _PreviewCard extends StatelessWidget {
  const _PreviewCard({
    required this.palette,
    required this.fontSize,
    required this.lineHeight,
  });

  final ReadingPalette palette;
  final double fontSize;
  final double lineHeight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 22),
      decoration: BoxDecoration(
        color: palette.background,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: palette.foreground.withValues(alpha: 0.08),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: palette.accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  'معاينة مباشرة',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: palette.accent,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const Spacer(),
              Icon(
                Icons.auto_stories_rounded,
                color: palette.muted,
                size: 20,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'القراءة الهادئة تمنح كل فكرة وقتها، وتجعل الصفحة مكانًا يعود إليه القلب مطمئنًا. '
            'جرّب المقاس الذي يريح عينيك، ولون الخلفية الأقرب لمزاجك.',
            textDirection: TextDirection.rtl,
            style: TextStyle(
              color: palette.foreground,
              fontSize: fontSize,
              height: lineHeight,
              fontWeight: FontWeight.w400,
              letterSpacing: 0.05,
            ),
          ),
        ],
      ),
    );
  }
}
