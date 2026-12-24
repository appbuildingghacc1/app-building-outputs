import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../utils/arabic_date.dart';
import '../widgets/common.dart';
import '../widgets/habit_form_sheet.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final habits = store.habits;
    final today = store.today;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'عاداتي',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      floatingActionButton: habits.isEmpty
          ? null
          : FloatingActionButton.extended(
              heroTag: null,
              onPressed: () {
                HapticFeedback.selectionClick();
                showHabitFormSheet(context, store: store);
              },
              icon: const Icon(Icons.add_rounded),
              label: const Text('عادة جديدة'),
            ),
      body: habits.isEmpty
          ? EmptyState(
              icon: Icons.check_circle_outline_rounded,
              title: 'لا توجد عادات بعد',
              message: 'أضف عادتك الأولى وتابع إنجازك يومًا بيوم دون اتصال بالإنترنت.',
              actionLabel: 'أضف عادتك الأولى',
              onAction: () {
                HapticFeedback.selectionClick();
                showHabitFormSheet(context, store: store);
              },
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
              children: [
                _SummaryCard(store: store),
                const SizedBox(height: 24),
                SectionHeader(
                  title: 'عادات اليوم',
                  trailing: '${store.doneToday} من ${store.total}',
                ),
                const SizedBox(height: 12),
                for (final habit in habits)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: TodayHabitCard(
                      habit: habit,
                      today: today,
                      onToggle: () {
                        if (habit.isDone(today)) {
                          HapticFeedback.selectionClick();
                        } else {
                          HapticFeedback.mediumImpact();
                        }
                        store.toggleHabit(habit, today);
                      },
                      onEdit: () {
                        HapticFeedback.selectionClick();
                        showHabitFormSheet(context, store: store, habit: habit);
                      },
                    ),
                  ),
              ],
            ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final total = store.total;
    final done = store.doneToday;
    final today = store.today;

    final String headline;
    final String message;
    if (total > 0 && done == total) {
      headline = 'يوم مكتمل!';
      message = 'أنجزت كل عادات اليوم، عمل رائع. حافظ على سلسلتك غدًا.';
    } else if (done == 0) {
      headline = 'عادات اليوم';
      message = 'لم تبدأ بعد، علّم أول عادة لتبدأ سلسلة نجاحك.';
    } else {
      headline = 'عادات اليوم';
      message = 'أنجزت $done من $total حتى الآن، واصل التقدم.';
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        formatFullDate(today),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        headline,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        message,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                ProgressRing(done: done, total: total),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                InfoPill(
                  icon: Icons.local_fire_department_rounded,
                  label: 'أفضل سلسلة: ${store.bestStreak}',
                ),
                InfoPill(
                  icon: Icons.calendar_today_rounded,
                  label: 'إنجازات آخر 7 أيام: ${store.completionsThisWeek}',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
