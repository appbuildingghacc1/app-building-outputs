import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../habit_store.dart';
import '../models.dart';
import '../widgets/common.dart';
import '../widgets/habit_editor.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  void _toggleHabit(BuildContext context, Habit habit) {
    final today = store.today;
    final wasComplete = store.isDayComplete(today);
    store.toggleHabit(habit.id, today);
    final isComplete = store.isDayComplete(today);

    if (isComplete && !wasComplete) {
      HapticFeedback.mediumImpact();
      final messenger = ScaffoldMessenger.of(context);
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        const SnackBar(content: Text('All done for today. Lovely work.')),
      );
      return;
    }

    if (wasComplete) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
    }
    HapticFeedback.selectionClick();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final today = store.today;
        final habits = store.habits;
        final total = habits.length;
        final completed = store.completedCount(today);

        return Scaffold(
          appBar: AppBar(
            toolbarHeight: 72,
            title: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Load 44-0',
                  style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 2),
                Text(
                  formatLongDate(today),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            actions: <Widget>[
              if (total > 0)
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: AppBarAddButton(
                    key: const ValueKey('today-new-habit-button'),
                    onPressed: () => showHabitEditorSheet(context, store),
                  ),
                ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
              if (total == 0) ...<Widget>[
                const SizedBox(height: 24),
                EmptyState(
                  icon: Icons.checklist_rounded,
                  title: 'Your day starts with one small habit',
                  message:
                      'Add something simple you can repeat each day. Your checklist will be waiting here.',
                  action: FilledButton.icon(
                    key: const ValueKey('empty-create-habit-button'),
                    onPressed: () => showHabitEditorSheet(context, store),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Create a habit'),
                  ),
                ),
              ] else ...<Widget>[
                _TodayHero(completed: completed, total: total),
                const SizedBox(height: 24),
                SectionHeader(
                  title: 'Daily checklist',
                  trailing: '$completed of $total done',
                ),
                const SizedBox(height: 12),
                for (var index = 0; index < habits.length; index++)
                  Padding(
                    padding: EdgeInsets.only(
                      bottom: index == habits.length - 1 ? 0 : 12,
                    ),
                    child: _HabitChecklistTile(
                      habit: habits[index],
                      completed: habits[index].isCompletedOn(today),
                      onToggle: () => _toggleHabit(context, habits[index]),
                    ),
                  ),
              ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _TodayHero extends StatelessWidget {
  const _TodayHero({required this.completed, required this.total});

  final int completed;
  final int total;

  String get _headline {
    if (completed == 0) return 'A fresh start';
    if (completed >= total) return 'All done for today';
    if (completed * 2 >= total) return 'More than halfway';
    return "You're on your way";
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final progress = total == 0 ? 0.0 : completed / total;
    final remaining = total - completed;
    final allDone = total > 0 && remaining == 0;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  "TODAY'S PROGRESS",
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onPrimaryContainer.withValues(alpha: 0.86),
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.7,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: scheme.primary,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    if (allDone) ...<Widget>[
                      Icon(Icons.check_rounded, size: 16, color: scheme.onPrimary),
                      const SizedBox(width: 4),
                    ],
                    Text(
                      allDone ? 'All done' : '$remaining left',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.onPrimary,
                        fontWeight: FontWeight.w700,
                        height: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              ProgressRing(
                value: progress,
                color: scheme.primary,
                trackColor: scheme.onPrimaryContainer.withValues(alpha: 0.12),
                labelColor: scheme.onPrimaryContainer,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      _headline,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: scheme.onPrimaryContainer,
                        fontWeight: FontWeight.w800,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '$completed of $total habits done',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onPrimaryContainer.withValues(alpha: 0.84),
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HabitChecklistTile extends StatelessWidget {
  const _HabitChecklistTile({
    required this.habit,
    required this.completed,
    required this.onToggle,
  });

  final Habit habit;
  final bool completed;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final radius = BorderRadius.circular(18);

    return Semantics(
      button: true,
      checked: completed,
      label: '${habit.name}, ${habit.period.label}, ${completed ? 'done' : 'not done'}',
      onTap: onToggle,
      excludeSemantics: true,
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: completed
                ? Colors.transparent
                : scheme.outlineVariant.withValues(alpha: 0.55),
          ),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: onToggle,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: <Widget>[
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: completed
                        ? scheme.secondaryContainer
                        : scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    habit.icon,
                    size: 24,
                    color: completed
                        ? scheme.onSecondaryContainer
                        : scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        habit.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: completed ? scheme.onSurfaceVariant : scheme.onSurface,
                          decoration: completed ? TextDecoration.lineThrough : null,
                          decorationColor: scheme.onSurfaceVariant,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: <Widget>[
                          Icon(
                            habit.period.icon,
                            size: 16,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              habit.period.label,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 48,
                  height: 48,
                  child: Center(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutBack,
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: completed ? scheme.primary : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: completed ? scheme.primary : scheme.outline,
                          width: 2,
                        ),
                      ),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 160),
                        transitionBuilder: (child, animation) {
                          return ScaleTransition(scale: animation, child: child);
                        },
                        child: completed
                            ? Icon(
                                Icons.check_rounded,
                                key: const ValueKey<bool>(true),
                                size: 20,
                                color: scheme.onPrimary,
                              )
                            : const SizedBox.shrink(key: ValueKey<bool>(false)),
                      ),
                    ),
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
