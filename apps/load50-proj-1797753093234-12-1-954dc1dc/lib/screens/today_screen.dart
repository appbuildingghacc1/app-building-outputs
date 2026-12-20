import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../utils/date_labels.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/habit_tile.dart';

/// Today's daily checklist.
class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    if (store.isEmpty) {
      return EmptyState(
        icon: Icons.checklist_rounded,
        title: 'Start your first habit',
        message:
            'Pick one small thing to do every day. It will show up here as a daily checklist you can tick off.',
        actionLabel: 'Create a habit',
        onAction: () => showHabitEditorSheet(context, store),
      );
    }

    final int done = store.completedToday;
    final int total = store.totalToday;
    final bool allDone = store.allDoneToday;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: <Widget>[
        _DailyProgressCard(date: store.today, done: done, total: total),
        const SizedBox(height: 24),
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                'Daily checklist',
                style: theme.textTheme.titleLarge,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: theme.colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '$done of $total done',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSecondaryContainer,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        for (final habit in store.habits)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: HabitTile(
              key: ValueKey<String>('habit-tile-${habit.id}'),
              habit: habit,
              done: store.isDoneToday(habit.id),
              streak: store.currentStreak(habit.id),
              onToggle: () {
                HapticFeedback.selectionClick();
                store.toggle(habit.id);
              },
            ),
          ),
        const SizedBox(height: 12),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          child: allDone
              ? const _AllDoneBanner(key: ValueKey<String>('all-done'))
              : SizedBox(
                  key: const ValueKey<String>('mark-all'),
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      HapticFeedback.mediumImpact();
                      store.markAllDoneToday();
                    },
                    icon: const Icon(Icons.done_all_rounded),
                    label: const Text('Mark all done'),
                  ),
                ),
        ),
      ],
    );
  }
}

class _DailyProgressCard extends StatelessWidget {
  const _DailyProgressCard({
    required this.date,
    required this.done,
    required this.total,
  });

  final DateTime date;
  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color onContainer = scheme.onPrimaryContainer;
    final double ratio = total == 0 ? 0 : done / total;

    final String message;
    if (total > 0 && done == total) {
      message = 'All done for today. Nice work!';
    } else if (done == 0) {
      message = 'Check off your first habit to get going.';
    } else {
      message = '${total - done} to go. Keep it up.';
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: scheme.primary,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  Icons.today_rounded,
                  size: 26,
                  color: scheme.onPrimary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      fullDateLabel(date),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: onContainer.withValues(alpha: 0.85),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      message,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: onContainer,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: <Widget>[
              Text(
                '$done',
                style: theme.textTheme.displaySmall?.copyWith(
                  color: onContainer,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'of $total habits done',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: onContainer.withValues(alpha: 0.9),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: ratio),
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOutCubic,
              builder: (BuildContext context, double value, Widget? child) {
                return LinearProgressIndicator(
                  value: value,
                  minHeight: 12,
                  color: scheme.primary,
                  backgroundColor: onContainer.withValues(alpha: 0.16),
                  semanticsLabel: 'Daily progress',
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _AllDoneBanner extends StatelessWidget {
  const _AllDoneBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final HabitSemanticColors semantic = HabitSemanticColors.of(context);
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: semantic.successContainer,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(
              Icons.check_circle_rounded,
              size: 28,
              color: semantic.onSuccessContainer,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'All done for today',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: semantic.onSuccessContainer,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Every habit is checked off. Come back tomorrow to keep your streaks going.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: semantic.onSuccessContainer,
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
