import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_scope.dart';
import '../theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/habit_tile.dart';
import '../widgets/progress_ring.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  static const List<String> _weekdays = <String>[
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const List<String> _months = <String>[
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  String _dateLabel(DateTime date) =>
      '${_weekdays[date.weekday - 1]}, ${_months[date.month - 1]} ${date.day}';

  String _message(int done, int total) {
    if (total == 0) return 'Add a habit to start your daily checklist.';
    if (done == 0) return 'A calm start is still a start.';
    if (done < total) return 'Nice momentum. Keep it gentle.';
    return 'Every habit checked. Enjoy the win.';
  }

  @override
  Widget build(BuildContext context) {
    final store = HabitScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final total = store.totalToday;
    final done = store.doneToday;
    final progress = store.todayProgress;
    final complete = total > 0 && done == total;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          const SliverAppBar.large(
            pinned: true,
            title: Text('Today'),
          ),
          if (store.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(
                icon: Icons.checklist_rounded,
                title: 'Your day is a blank slate',
                message:
                    'Add a habit to build a gentle checklist you can '
                    'tick off each day.',
                action: FilledButton.icon(
                  onPressed: () => showHabitEditor(context),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add your first habit'),
                ),
              ),
            )
          else ...[
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
              sliver: SliverToBoxAdapter(
                child: Card(
                  color: scheme.surfaceContainerHigh,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        ProgressRing(
                          value: progress,
                          size: 88,
                          strokeWidth: 10,
                          color: complete ? scheme.success : scheme.primary,
                          child: Text(
                            '${(progress * 100).round()}%',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _dateLabel(store.today),
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: scheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                complete
                                    ? 'All done for today'
                                    : '$done of $total complete',
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                _message(done, total),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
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
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
              sliver: SliverToBoxAdapter(
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Daily checklist',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: complete
                            ? scheme.successContainer
                            : scheme.secondaryContainer,
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            complete
                                ? Icons.check_circle_rounded
                                : Icons.radio_button_unchecked_rounded,
                            size: 16,
                            color: complete
                                ? scheme.success
                                : scheme.onSecondaryContainer,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '$done / $total',
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: complete
                                  ? scheme.success
                                  : scheme.onSecondaryContainer,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              sliver: SliverList.separated(
                itemCount: store.habits.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final habit = store.habits[index];
                  return HabitTile(
                    habit: habit,
                    done: habit.isDone(store.today),
                    streak: habit.streakOn(store.today),
                    onTap: () {
                      HapticFeedback.lightImpact();
                      store.toggleToday(habit);
                    },
                  );
                },
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
              sliver: SliverToBoxAdapter(
                child: FilledButton.icon(
                  onPressed: () => showHabitEditor(context),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('New habit'),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
