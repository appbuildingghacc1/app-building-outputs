import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../utils/date_utils.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_checklist_tile.dart';
import '../widgets/habit_editor_sheet.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Today'),
        actions: [
          IconButton(
            tooltip: 'Add habit',
            onPressed: () => showHabitEditor(context, store),
            icon: const Icon(Icons.add_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final scheme = context.colors;
          final texts = context.texts;
          final today = store.today;
          final habits = store.habits;

          if (habits.isEmpty) {
            return EmptyState(
              icon: Icons.checklist_rounded,
              title: 'Your checklist is empty',
              message:
                  'Add your first habit and start a calm daily check-in routine.',
              actionLabel: 'Add a habit',
              onAction: () => showHabitEditor(context, store),
            );
          }

          final done = store.doneCount(today);
          final total = habits.length;
          final allDone = done == total;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              Text(
                friendlyDate(today),
                style: texts.titleMedium?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'One small check-in at a time.',
                style: texts.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              _DailyProgressCard(
                done: done,
                total: total,
                ratio: store.completionRatio(today),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Daily checklist',
                      style: texts.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '$done of $total',
                    style: texts.labelLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              for (final habit in habits)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: HabitChecklistTile(
                    habit: habit,
                    done: habit.isDone(today),
                    streak: store.currentStreak(habit),
                    onToggle: () => store.toggleHabit(habit.id, today),
                  ),
                ),
              const SizedBox(height: 8),
              if (allDone)
                OutlinedButton.icon(
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    store.clearDay(today);
                  },
                  icon: const Icon(Icons.restart_alt_rounded),
                  label: const Text('Reset today'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                )
              else
                FilledButton.icon(
                  onPressed: () {
                    HapticFeedback.mediumImpact();
                    store.completeAll(today);
                  },
                  icon: const Icon(Icons.done_all_rounded),
                  label: const Text('Complete all'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _DailyProgressCard extends StatelessWidget {
  const _DailyProgressCard({
    required this.done,
    required this.total,
    required this.ratio,
  });

  final int done;
  final int total;
  final double ratio;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final texts = context.texts;
    final semantic = context.semanticColors;
    final allDone = total > 0 && done == total;
    final percent = (ratio * 100).round();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  "Today's progress",
                  style: texts.labelLarge?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (allDone) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: semantic.successContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.verified_rounded,
                        size: 16,
                        color: semantic.onSuccessContainer,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'All done',
                        style: texts.labelMedium?.copyWith(
                          color: semantic.onSuccessContainer,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '$done of $total habits checked',
            style: texts.headlineSmall?.copyWith(
              color: scheme.onPrimaryContainer,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 10,
              color: scheme.primary,
              backgroundColor:
                  scheme.onPrimaryContainer.withValues(alpha: 0.14),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  allDone
                      ? 'Every habit is checked off. Nice work.'
                      : '${total - done} left for today',
                  style: texts.bodyMedium?.copyWith(
                    color: scheme.onPrimaryContainer,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$percent%',
                style: texts.labelLarge?.copyWith(
                  color: scheme.onPrimaryContainer,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
