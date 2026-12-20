import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../utils/dates.dart';
import '../widgets/habit_editor.dart';

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  late DateTime _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.store.today;
  }

  @override
  Widget build(BuildContext context) {
    final HabitStore store = widget.store;
    return AnimatedBuilder(
      animation: store,
      builder: (BuildContext context, Widget? _) {
        final List<Habit> habits = store.habits;
        final int done = store.completedOn(_selected);
        final int total = habits.length;
        final double progress = store.progressFor(_selected);
        final bool isToday = sameDay(_selected, store.today);

        return Scaffold(
          body: CustomScrollView(
            slivers: <Widget>[
              SliverAppBar.large(
                title: const Text('Today'),
                actions: <Widget>[
                  IconButton(
                    tooltip: 'Add habit',
                    onPressed: () => showHabitEditor(context, store),
                    icon: const Icon(Icons.add_rounded),
                  ),
                  const SizedBox(width: 4),
                ],
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      _WeekStrip(
                        store: store,
                        selected: _selected,
                        onSelect: (DateTime day) {
                          HapticFeedback.selectionClick();
                          setState(() => _selected = day);
                        },
                      ),
                      const SizedBox(height: 16),
                      _ProgressCard(
                        appName: 'Load 23-1',
                        done: done,
                        total: total,
                        progress: progress,
                        message: _message(progress, total),
                      ),
                      const SizedBox(height: 24),
                      _SectionHeader(
                        title: isToday
                            ? 'Daily checklist'
                            : 'Checklist · ${formatLongDate(_selected)}',
                        trailing: total == 0 ? null : '$done of $total',
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
              if (total == 0)
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverToBoxAdapter(
                    child: _EmptyChecklist(
                      onAdd: () => showHabitEditor(context, store),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList.builder(
                    itemCount: total,
                    itemBuilder: (BuildContext context, int index) {
                      final Habit habit = habits[index];
                      final bool completed =
                          store.isCompleted(habit.id, _selected);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _HabitTile(
                          habit: habit,
                          completed: completed,
                          streak: store.currentStreak(habit.id),
                          onToggle: () {
                            HapticFeedback.lightImpact();
                            store.toggleCompletion(habit.id, _selected);
                          },
                        ),
                      );
                    },
                  ),
                ),
              if (isToday && total > 0)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                  sliver: SliverToBoxAdapter(
                    child: _AllDoneNote(progress: progress),
                  ),
                ),
              const SliverToBoxAdapter(child: SizedBox(height: 32)),
            ],
          ),
        );
      },
    );
  }

  String _message(double progress, int total) {
    if (total == 0) {
      return 'Add a habit and start a daily checklist.';
    }
    if (progress <= 0) {
      return 'A fresh start. Check off your first habit.';
    }
    if (progress < 0.5) {
      return 'Nice start. Keep the momentum going.';
    }
    if (progress < 1) {
      return 'Almost there. Finish strong.';
    }
    return 'All done for today. Well done.';
  }
}

class _WeekStrip extends StatelessWidget {
  const _WeekStrip({
    required this.store,
    required this.selected,
    required this.onSelect,
  });

  final HabitStore store;
  final DateTime selected;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final List<DateTime> days = List<DateTime>.generate(7, (int index) {
      return dateOnly(store.today.subtract(Duration(days: 6 - index)));
    });
    return Row(
      children: <Widget>[
        for (final DateTime day in days)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: _DayChip(
                date: day,
                selected: sameDay(day, selected),
                isToday: sameDay(day, store.today),
                done: store.completedOn(day),
                total: store.habitCount,
                onTap: () => onSelect(day),
              ),
            ),
          ),
      ],
    );
  }
}

class _DayChip extends StatelessWidget {
  const _DayChip({
    required this.date,
    required this.selected,
    required this.isToday,
    required this.done,
    required this.total,
    required this.onTap,
  });

  final DateTime date;
  final bool selected;
  final bool isToday;
  final int done;
  final int total;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final double ratio = total == 0 ? 0 : done / total;
    final Color fg = selected ? scheme.onPrimary : scheme.onSurface;
    final Color sub =
        selected ? scheme.onPrimary.withValues(alpha: 0.85) : scheme.onSurfaceVariant;
    final Color dotColor;
    if (ratio >= 1) {
      dotColor = selected ? scheme.onPrimary : scheme.primary;
    } else if (ratio > 0) {
      dotColor = selected
          ? scheme.onPrimary.withValues(alpha: 0.7)
          : scheme.primary.withValues(alpha: 0.55);
    } else {
      dotColor = Colors.transparent;
    }

    return Semantics(
      button: true,
      selected: selected,
      label: '${formatLongDate(date)}, $done of $total complete',
      child: Material(
        color: selected ? scheme.primary : scheme.surfaceContainerHigh,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: !selected && isToday
              ? BorderSide(color: scheme.primary, width: 1.5)
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  weekdayLetter(date),
                  style: text.labelSmall?.copyWith(
                    color: sub,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${date.day}',
                  style: text.titleMedium?.copyWith(
                    color: fg,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: dotColor,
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

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({
    required this.appName,
    required this.done,
    required this.total,
    required this.progress,
    required this.message,
  });

  final String appName;
  final int done;
  final int total;
  final double progress;
  final String message;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 96,
            height: 96,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: progress),
              duration: const Duration(milliseconds: 450),
              curve: Curves.easeOutCubic,
              builder: (BuildContext context, double value, Widget? _) {
                return Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    SizedBox.expand(
                      child: CircularProgressIndicator(
                        value: value,
                        strokeWidth: 10,
                        strokeCap: StrokeCap.round,
                        backgroundColor: scheme.surfaceContainerHighest,
                        color: scheme.primary,
                      ),
                    ),
                    Text(
                      '${(value * 100).round()}%',
                      style: text.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  appName.toUpperCase(),
                  style: text.labelSmall?.copyWith(
                    letterSpacing: 1.2,
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$done of $total complete',
                  style: text.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  message,
                  style: text.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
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

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.trailing});

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        Expanded(
          child: Text(
            title,
            style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        if (trailing != null) ...<Widget>[
          const SizedBox(width: 8),
          Text(
            trailing!,
            style: text.labelLarge?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ],
    );
  }
}

class _HabitTile extends StatelessWidget {
  const _HabitTile({
    required this.habit,
    required this.completed,
    required this.streak,
    required this.onToggle,
  });

  final Habit habit;
  final bool completed;
  final int streak;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      checked: completed,
      label: '${habit.name}, ${completed ? 'done' : 'not done'}',
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onToggle,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: <Widget>[
                Container(
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: habit.color.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    habit.emoji,
                    style: const TextStyle(fontSize: 24),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        habit.name,
                        style: text.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: completed
                              ? scheme.onSurfaceVariant
                              : scheme.onSurface,
                          decoration: completed
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        streak > 0
                            ? '$streak day streak'
                            : 'Start a streak today',
                        style: text.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: completed ? scheme.primary : Colors.transparent,
                    border: Border.all(
                      color: completed ? scheme.primary : scheme.outline,
                      width: 2,
                    ),
                  ),
                  child: completed
                      ? Icon(
                          Icons.check_rounded,
                          size: 20,
                          color: scheme.onPrimary,
                        )
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AllDoneNote extends StatelessWidget {
  const _AllDoneNote({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    if (progress < 1) {
      return const SizedBox.shrink();
    }
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: <Widget>[
          Icon(Icons.celebration_outlined, color: scheme.onPrimaryContainer),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Checklist complete. See you tomorrow.',
              style: text.bodyMedium?.copyWith(
                color: scheme.onPrimaryContainer,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyChecklist extends StatelessWidget {
  const _EmptyChecklist({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: <Widget>[
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: scheme.secondaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.checklist_rounded,
              size: 32,
              color: scheme.onSecondaryContainer,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'No habits yet',
            style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            'Add a habit to start your daily checklist.',
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add your first habit'),
          ),
        ],
      ),
    );
  }
}
