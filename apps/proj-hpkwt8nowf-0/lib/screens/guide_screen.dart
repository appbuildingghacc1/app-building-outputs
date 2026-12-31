import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class GuideScreen extends StatelessWidget {
  const GuideScreen({
    super.key,
    required this.onStartBuilding,
    required this.onReplayGuide,
  });

  final VoidCallback onStartBuilding;
  final VoidCallback onReplayGuide;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          Text(
            'دليل البداية',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'خطوات بسيطة تنقلك من الفكرة إلى تطبيق جاهز للمعاينة.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 24),
          const _GuideStep(
            number: '1',
            icon: Icons.explore_rounded,
            title: 'اختر قالباً',
            body:
                'تصفح معرض القوالب واضغط على القالب الأقرب لفكرتك لعرض تفاصيله ومزاياه.',
          ),
          const _GuideStep(
            number: '2',
            icon: Icons.tune_rounded,
            title: 'عدّل المحتوى والألوان',
            body:
                'غيّر اسم التطبيق ووصفه، اختر اللون الرئيسي، وأضف المزايا أو أزلها كما تحب.',
          ),
          const _GuideStep(
            number: '3',
            icon: Icons.visibility_rounded,
            title: 'عاين النتيجة',
            body:
                'اضغط على زر المعاينة لترى شكلاً تقريبياً لتطبيقك بأسمائه وألوانه ومزاياه.',
          ),
          const _GuideStep(
            number: '4',
            icon: Icons.bookmark_add_rounded,
            title: 'احفظ مشروعك',
            body:
                'احفظ المشروع ليظهر في تبويب مشاريعي، ويمكنك فتحه لاحقاً لتعديله من جديد.',
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.lightbulb_rounded,
                  color: scheme.primary,
                  size: 22,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'نصيحة سريعة',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'عاين مشروعك قبل الحفظ لتتأكد من الاسم واللون والمزايا.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.6,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () {
              HapticFeedback.selectionClick();
              onStartBuilding();
            },
            icon: const Icon(Icons.grid_view_rounded),
            label: const Text('ابدأ من القوالب'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () {
              HapticFeedback.selectionClick();
              onReplayGuide();
            },
            icon: const Icon(Icons.replay_rounded),
            label: const Text('إعادة عرض الدليل'),
          ),
        ],
      ),
    );
  }
}

class _GuideStep extends StatelessWidget {
  const _GuideStep({
    required this.number,
    required this.icon,
    required this.title,
    required this.body,
  });

  final String number;
  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: scheme.secondaryContainer,
              shape: BoxShape.circle,
            ),
            child: Text(
              number,
              style: theme.textTheme.titleLarge?.copyWith(
                color: scheme.onSecondaryContainer,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Icon(icon, size: 20, color: scheme.primary),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  body,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
