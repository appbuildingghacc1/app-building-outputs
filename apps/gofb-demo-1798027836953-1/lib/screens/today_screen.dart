import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/habit_tile.dart';
import '../widgets/progress_ring.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  void _toggleHabit(Habit habit) {
    store.toggleHabit(habit.id);
    HapticFeedback.lightImpact();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final habits = store.habits;

        return CustomScrollView(
          key: const PageStorageKey<String>('today-scroll'),
          slivers: [
            const SliverAppBar.large(title: Text('Today')),
            if (habits.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.checklist_rounded,
                  title: 'Start with one small habit',
                  message:
                      'Add something you want to do each day. Your checklist and progress will appear here.',
                  action: FilledButton.icon(
                    key: const Key('empty-add-habit-button'),
                    onPressed: () => showHabitEditor(context, store),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Create your first habit'),
                  ),
                ),
              )
            else ...[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 4, 24, 0),
                sliver: SliverList.list(
                  children: [
                    _GreetingHeader(today: store.today),
                    const SizedBox(height: 20),
                    _DailyProgressCard(store: store),
                    const SizedBox(height: 28),
                    _ChecklistHeader(store: store),
                    const SizedBox(height: 14),
                  ],
                ),
              ),
              for (final period in HabitPeriod.values)
                if (store.habitsForPeriod(period).isNotEmpty)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 14),
                    sliver: SliverList.list(
                      children: [
                        _PeriodHeader(period: period),
                        const SizedBox(height: 10),
                        for (final habit in store.habitsForPeriod(period))
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: TodayHabitTile(
                              habit: habit,
                              done: store.isCompleted(habit),
                              streak: store.currentStreak(habit),
                              onToggle: () => _toggleHabit(habit),
                            ),
                          ),
                      ],
                    ),
                  ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 4, 24, 32),
                sliver: SliverToBoxAdapter(
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      key: const Key('new-habit-button'),
                      onPressed: () => showHabitEditor(context, store),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('New habit'),
                    ),
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _GreetingHeader extends StatelessWidget {
  const _GreetingHeader({required this.today});

  final DateTime today;

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good morning';
    }
    if (hour < 17) {
      return 'Good afternoon';
    }
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dateLabel = MaterialLocalizations.of(context).formatFullDate(today);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          dateLabel,
          style: theme.textTheme.labelLarge?.copyWith(
            color: scheme.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          _greeting(),
          style: theme.textTheme.headlineSmall?.copyWith(
            color: scheme.onSurface,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Here is your gentle plan for today.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _DailyProgressCard extends StatelessWidget {
  const _DailyProgressCard({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = theme.semantic;
    final total = store.totalHabits;
    final done = store.todayCompleted;
    final progress = store.todayProgress;
    final allDone = total > 0 && done == total;

    final background = allDone ? semantic.successContainer : scheme.primaryContainer;
    final foreground = allDone ? semantic.onSuccessContainer : scheme.onPrimaryContainer;
    final title = allDone ? 'All done for today' : 'Daily progress';
    final countLabel = '$done of $total ${total == 1 ? 'habit' : 'habits'} done';
    final supportive = allDone
        ? 'You showed up for yourself today. Enjoy the rest.'
        : done == 0
            ? 'One small check is enough to begin.'
            : 'A little progress every day adds up.';

    return AnimatedContainer(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  countLabel,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: foreground,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  supportive,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: foreground,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          ProgressRing(
            value: progress,
            size: 84,
            strokeWidth: 9,
            color: foreground,
            trackColor: foreground.withValues(alpha: 0.16),
            semanticsLabel:
                'Daily progress: $done of $total habits done. $supportive',
            center: Text(
              '${(progress * 100).round()}%',
              style: theme.textTheme.titleMedium?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChecklistHeader extends StatelessWidget {
  const _ChecklistHeader({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Row(
      children: [
        Expanded(
          child: Text(
            'Daily checklist',
            style: theme.textTheme.titleLarge?.copyWith(
              color: scheme.onSurface,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: scheme.secondaryContainer,
            borderRadius: BorderRadius.circular(99),
          ),
          child: Text(
            '${store.todayCompleted}/${store.totalHabits}',
            style: theme.textTheme.labelMedium?.copyWith(
              color: scheme.onSecondaryContainer,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _PeriodHeader extends StatelessWidget {
  const _PeriodHeader({required this.period});

  final HabitPeriod period;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Semantics(
      header: true,
      child: Row(
        children: [
          Icon(period.icon, size: 18, color: scheme.primary),
          const SizedBox(width: 8),
          Text(
            period.label,
            style: theme.textTheme.titleSmall?.copyWith(
              color: scheme.onSurfaceVariant,
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Divider(color: scheme.outlineVariant.withValues(alpha: 0.7))),
        ],
      ),
    );
  }
}
