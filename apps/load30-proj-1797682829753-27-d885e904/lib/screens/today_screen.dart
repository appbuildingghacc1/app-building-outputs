import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controller.dart';
import '../dates.dart';
import '../models.dart';
import '../widgets/common.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({
    super.key,
    required this.controller,
    required this.selectedDate,
    required this.onSelectDate,
    required this.onAddHabit,
    required this.onEditHabit,
    required this.onBackToToday,
  });

  final HabitTrackerController controller;
  final DateTime selectedDate;
  final ValueChanged<DateTime> onSelectDate;
  final VoidCallback onAddHabit;
  final ValueChanged<Habit> onEditHabit;
  final VoidCallback onBackToToday;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, Widget? _) {
        final ThemeData theme = Theme.of(context);
        final ColorScheme scheme = theme.colorScheme;
        final DateTime today = controller.today;
        final List<DateTime> days = lastSevenDays(today);

        DateTime selected = today;
        for (final DateTime day in days) {
          if (isSameDay(day, selectedDate)) {
            selected = day;
            break;
          }
        }
        final bool isToday = isSameDay(selected, today);
        final List<Habit> allHabits = controller.habits;
        final List<Habit> dueHabits = controller.habitsFor(selected);
        final int completed = dueHabits
            .where((Habit habit) => controller.isCompleted(habit.id, selected))
            .length;
        final int total = dueHabits.length;
        final double horizontal = pagePaddingFor(context);

        return CustomScrollView(
          key: const PageStorageKey<String>('today-scroll'),
          slivers: <Widget>[
            const SliverAppBar.large(title: Text('Today')),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(horizontal, 0, horizontal, 32),
              sliver: SliverList.list(
                children: <Widget>[
                  Text(
                    isToday
                        ? 'Today, ${formatLongDate(selected)}'
                        : formatLongDate(selected),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (allHabits.isEmpty) ...<Widget>[
                    const SizedBox(height: 8),
                    EmptyState(
                      icon: Icons.checklist_rounded,
                      title: 'Build your first ritual',
                      message:
                          'Pick one small habit to check off each day. You can add more whenever you are ready.',
                      actionLabel: 'Create a habit',
                      onAction: onAddHabit,
                    ),
                  ] else ...<Widget>[
                    _WeekStrip(
                      days: days,
                      selected: selected,
                      today: today,
                      onSelect: onSelectDate,
                    ),
                    const SizedBox(height: 24),
                    _ProgressCard(
                      completed: completed,
                      total: total,
                      isToday: isToday,
                    ),
                    const SizedBox(height: 24),
                    Semantics(
                      header: true,
                      child: Text(
                        'Daily checklist',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (dueHabits.isEmpty)
                      EmptyState(
                        icon: Icons.spa_rounded,
                        title: isToday ? 'A free day' : 'Nothing was planned',
                        message: isToday
                            ? 'No habits are scheduled for today. Enjoy the pause, or add something new.'
                            : 'No habits were scheduled for this day. Enjoy the pause.',
                        actionLabel: isToday ? 'Add a habit' : 'Back to today',
                        actionIcon:
                            isToday ? Icons.add_rounded : Icons.today_rounded,
                        onAction: isToday ? onAddHabit : onBackToToday,
                        primaryAction: false,
                      )
                    else ...<Widget>[
                      for (final Habit habit in dueHabits)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _HabitChecklistCard(
                            habit: habit,
                            completed:
                                controller.isCompleted(habit.id, selected),
                            streak: controller.streakFor(habit),
                            scheduleLabel: repeatLabel(habit.weekdays),
                            onToggle: () =>
                                controller.toggleCompletion(habit.id, selected),
                            onEdit: () => onEditHabit(habit),
                          ),
                        ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: onAddHabit,
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('Add another habit'),
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _WeekStrip extends StatelessWidget {
  const _WeekStrip({
    required this.days,
    required this.selected,
    required this.today,
    required this.onSelect,
  });

  final List<DateTime> days;
  final DateTime selected;
  final DateTime today;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(
            'Your week',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          reverse: true,
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            children: <Widget>[
              for (final DateTime day in days)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _DayTile(
                    day: day,
                    isSelected: isSameDay(day, selected),
                    isToday: isSameDay(day, today),
                    onTap: () {
                      HapticFeedback.selectionClick();
                      onSelect(day);
                    },
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DayTile extends StatelessWidget {
  const _DayTile({
    required this.day,
    required this.isSelected,
    required this.isToday,
    required this.onTap,
  });

  final DateTime day;
  final bool isSelected;
  final bool isToday;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color foreground = isSelected ? scheme.onPrimary : scheme.onSurface;
    final Color secondary = isSelected
        ? scheme.onPrimary.withValues(alpha: 0.86)
        : scheme.onSurfaceVariant;

    return Semantics(
      button: true,
      selected: isSelected,
      label: '${isToday ? 'Today, ' : ''}${formatLongDate(day)}',
      child: ExcludeSemantics(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          constraints: const BoxConstraints(minWidth: 56, minHeight: 72),
          decoration: BoxDecoration(
            color: isSelected ? scheme.primary : scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected
                  ? scheme.primary
                  : scheme.outlineVariant.withValues(alpha: 0.55),
            ),
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 10,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Text(
                      isToday ? 'Today' : weekdayShort(day),
                      maxLines: 1,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: secondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${day.day}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w800,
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

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({
    required this.completed,
    required this.total,
    required this.isToday,
  });

  final int completed;
  final int total;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool hasHabits = total > 0;
    final double ratio = hasHabits ? completed / total : 0;
    final int percent = (ratio * 100).round();
    final int remaining = total - completed;

    final String countText = hasHabits
        ? '$completed of $total ${total == 1 ? 'habit' : 'habits'} complete'
        : 'Nothing scheduled';
    final String message;
    if (!hasHabits) {
      message = 'A free day is part of the rhythm, too.';
    } else if (remaining <= 0) {
      message = 'All done. Lovely work.';
    } else if (remaining == 1) {
      message = 'One habit left. You have got this.';
    } else {
      message = '$remaining habits left. One at a time.';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  isToday ? "Today's progress" : 'Progress for this day',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  countText,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  message,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onPrimaryContainer.withValues(alpha: 0.86),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          ProgressRing(
            progress: ratio,
            size: 104,
            strokeWidth: 11,
            centerText: hasHabits ? '$percent%' : 'Free',
            caption: hasHabits ? 'done' : 'day',
            color: scheme.onPrimaryContainer,
            trackColor: scheme.onPrimaryContainer.withValues(alpha: 0.16),
            textColor: scheme.onPrimaryContainer,
          ),
        ],
      ),
    );
  }
}

class _HabitChecklistCard extends StatelessWidget {
  const _HabitChecklistCard({
    required this.habit,
    required this.completed,
    required this.streak,
    required this.scheduleLabel,
    required this.onToggle,
    required this.onEdit,
  });

  final Habit habit;
  final bool completed;
  final int streak;
  final String scheduleLabel;
  final VoidCallback onToggle;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final String status = completed
        ? 'Done · ${streakLabel(streak)}'
        : '$scheduleLabel · ${streakLabel(streak)}';

    return Material(
      color: scheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
          child: Row(
            children: <Widget>[
              HabitBadge(
                iconIndex: habit.iconIndex,
                toneIndex: habit.toneIndex,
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
                        fontWeight: FontWeight.w700,
                        color: completed
                            ? scheme.onSurfaceVariant
                            : scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      status,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              _RoundCheck(
                completed: completed,
                habitName: habit.name,
                onToggle: onToggle,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoundCheck extends StatelessWidget {
  const _RoundCheck({
    required this.completed,
    required this.habitName,
    required this.onToggle,
  });

  final bool completed;
  final String habitName;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Semantics(
      button: true,
      toggled: completed,
      label:
          completed ? 'Mark $habitName as not done' : 'Mark $habitName as done',
      child: ExcludeSemantics(
        child: SizedBox(
          width: 52,
          height: 52,
          child: Material(
            color: Colors.transparent,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () {
                HapticFeedback.lightImpact();
                onToggle();
              },
              child: Center(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOut,
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: completed ? scheme.primary : Colors.transparent,
                    border: Border.all(
                      color: completed ? scheme.primary : scheme.outline,
                      width: 2,
                    ),
                  ),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    transitionBuilder: (
                      Widget child,
                      Animation<double> animation,
                    ) {
                      return ScaleTransition(scale: animation, child: child);
                    },
                    child: completed
                        ? Icon(
                            Icons.check_rounded,
                            key: const ValueKey<String>('checked'),
                            size: 24,
                            color: scheme.onPrimary,
                          )
                        : const SizedBox.shrink(
                            key: ValueKey<String>('unchecked'),
                          ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
