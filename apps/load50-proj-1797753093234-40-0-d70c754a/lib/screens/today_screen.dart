import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_tracker.dart';
import '../utils/dates.dart';
import '../widgets/common.dart';
import '../widgets/habit_editor_sheet.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.tracker});

  final HabitTracker tracker;

  Future<void> _addHabit(BuildContext context) async {
    final bool? added = await showHabitEditorSheet(context, tracker: tracker);
    if (added == true && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Habit added to your checklist.')),
        );
    }
  }

  void _toggleHabit(Habit habit) {
    final DateTime day = tracker.selectedDate;
    final bool wasDone = tracker.isDone(habit.id, day);
    tracker.toggleHabit(habit.id, day);
    if (!wasDone && tracker.allDoneOn(day)) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.selectionClick();
    }
  }

  @override
  Widget build(BuildContext context) {
    final DateTime today = tracker.today;
    final DateTime selected = tracker.selectedDate;
    final bool viewingToday = isSameDay(selected, today);
    final List<Habit> habits = tracker.habitsOn(selected);
    final int total = habits.length;
    final int completed = tracker.completedOn(selected);

    return CustomScrollView(
      key: const PageStorageKey<String>('today-scroll'),
      slivers: <Widget>[
        const SliverAppBar(
          title: PageTitle('Today'),
          titleSpacing: 0,
          pinned: true,
          toolbarHeight: 68,
        ),
        SliverToBoxAdapter(
          child: PageContent(
            children: <Widget>[
              _DayGreeting(
                selected: selected,
                today: today,
                viewingToday: viewingToday,
              ),
              const SizedBox(height: 16),
              _WeekStrip(tracker: tracker),
              const SizedBox(height: 16),
              if (total > 0) ...<Widget>[
                _ProgressHero(
                  completed: completed,
                  total: total,
                  viewingToday: viewingToday,
                ),
              ] else ...<Widget>[
                EmptyStateCard(
                  icon: tracker.hasHabits
                      ? Icons.event_available_rounded
                      : Icons.checklist_rounded,
                  title: tracker.hasHabits
                      ? 'Nothing scheduled'
                      : 'Start with one small habit',
                  message: tracker.hasHabits
                      ? 'No habits were on your list for this day.'
                      : 'Add something you can repeat in a couple of minutes. It will show up here every day.',
                  actionLabel:
                      tracker.hasHabits ? 'Back to today' : 'Create a habit',
                  actionIcon: tracker.hasHabits
                      ? Icons.today_rounded
                      : Icons.add_rounded,
                  onAction: tracker.hasHabits
                      ? tracker.goToToday
                      : () => _addHabit(context),
                ),
              ],
              if (total > 0) ...<Widget>[
                const SizedBox(height: 24),
                _ChecklistHeader(completed: completed, total: total),
                const SizedBox(height: 12),
                for (int i = 0; i < habits.length; i++) ...<Widget>[
                  if (i > 0) const SizedBox(height: 12),
                  _HabitChecklistCard(
                    habit: habits[i],
                    done: tracker.isDone(habits[i].id, selected),
                    onToggle: () => _toggleHabit(habits[i]),
                  ),
                ],
                const SizedBox(height: 20),
                PrimaryButton(
                  label: 'Add a habit',
                  icon: Icons.add_rounded,
                  onPressed: () => _addHabit(context),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _DayGreeting extends StatelessWidget {
  const _DayGreeting({
    required this.selected,
    required this.today,
    required this.viewingToday,
  });

  final DateTime selected;
  final DateTime today;
  final bool viewingToday;

  String get _greeting {
    if (!viewingToday) {
      return relativeDayLabel(selected, today);
    }
    final int hour = DateTime.now().hour;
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
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          _greeting,
          style: theme.textTheme.headlineSmall?.copyWith(
            color: scheme.onSurface,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          formatFullDate(selected),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _WeekStrip extends StatelessWidget {
  const _WeekStrip({required this.tracker});

  final HabitTracker tracker;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final List<DateTime> days = <DateTime>[
      for (var i = 6; i >= 0; i--) addDays(tracker.today, -i),
    ];
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: <Widget>[
          for (final DateTime day in days)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: _DayPill(
                  day: day,
                  selected: isSameDay(day, tracker.selectedDate),
                  isToday: isSameDay(day, tracker.today),
                  completed: tracker.completedOn(day),
                  total: tracker.totalOn(day),
                  onTap: () {
                    HapticFeedback.selectionClick();
                    tracker.selectDate(day);
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _DayPill extends StatelessWidget {
  const _DayPill({
    required this.day,
    required this.selected,
    required this.isToday,
    required this.completed,
    required this.total,
    required this.onTap,
  });

  final DateTime day;
  final bool selected;
  final bool isToday;
  final int completed;
  final int total;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color foreground = selected ? scheme.onPrimary : scheme.onSurface;
    final Color muted = selected
        ? scheme.onPrimary.withValues(alpha: 0.86)
        : scheme.onSurfaceVariant;
    final Color markerColor = selected ? scheme.onPrimary : scheme.primary;
    final String status =
        total == 0 ? 'No habits scheduled' : '$completed of $total habits done';

    return Semantics(
      button: true,
      selected: selected,
      label: '${weekdayLong(day)}, ${day.day} ${monthLong(day)}. $status.',
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: selected ? scheme.primary : Colors.transparent,
        animationDuration: const Duration(milliseconds: 200),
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
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 9),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  weekdayLetter(day),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: muted,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${day.day}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: foreground,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 5),
                _DayMarker(
                  completed: completed,
                  total: total,
                  color: markerColor,
                  hollowColor: selected
                      ? scheme.onPrimary.withValues(alpha: 0.7)
                      : scheme.outline,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DayMarker extends StatelessWidget {
  const _DayMarker({
    required this.completed,
    required this.total,
    required this.color,
    required this.hollowColor,
  });

  final int completed;
  final int total;
  final Color color;
  final Color hollowColor;

  @override
  Widget build(BuildContext context) {
    if (total > 0 && completed >= total) {
      return Icon(Icons.check_rounded, size: 14, color: color);
    }
    if (completed > 0) {
      return Container(
        width: 7,
        height: 7,
        margin: const EdgeInsets.symmetric(vertical: 3.5),
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
    }
    return Container(
      width: 7,
      height: 7,
      margin: const EdgeInsets.symmetric(vertical: 3.5),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: hollowColor, width: 1.5),
      ),
    );
  }
}

class _ProgressHero extends StatelessWidget {
  const _ProgressHero({
    required this.completed,
    required this.total,
    required this.viewingToday,
  });

  final int completed;
  final int total;
  final bool viewingToday;

  String get _message {
    if (completed == 0) {
      return viewingToday
          ? 'Pick one small win to get your checklist moving.'
          : 'Nothing checked off for this day yet.';
    }
    if (completed >= total) {
      return viewingToday
          ? 'All done. You showed up for yourself today.'
          : 'Everything was checked off for this day.';
    }
    if (completed * 2 < total) {
      return 'A good start. Keep the momentum going.';
    }
    if (completed + 1 == total) {
      return 'One more to finish strong.';
    }
    return 'More than halfway there. Keep going.';
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color foreground = scheme.onPrimaryContainer;
    final double progress = total == 0 ? 0 : completed / total;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: foreground,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.check_rounded,
                  size: 20,
                  color: scheme.primaryContainer,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'LOAD 40-0',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.1,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: <Widget>[
              Semantics(
                label: '$completed of $total habits complete',
                excludeSemantics: true,
                child: SizedBox(
                  width: 84,
                  height: 84,
                  child: Stack(
                    alignment: Alignment.center,
                    children: <Widget>[
                      TweenAnimationBuilder<double>(
                        tween: Tween<double>(begin: 0, end: progress),
                        duration: const Duration(milliseconds: 420),
                        curve: Curves.easeOutCubic,
                        builder: (
                          BuildContext context,
                          double value,
                          Widget? child,
                        ) {
                          return SizedBox(
                            width: 84,
                            height: 84,
                            child: CircularProgressIndicator(
                              value: value,
                              strokeWidth: 8,
                              strokeCap: StrokeCap.round,
                              backgroundColor: foreground.withValues(
                                alpha: 0.16,
                              ),
                              color: foreground,
                            ),
                          );
                        },
                      ),
                      Text(
                        '$completed/$total',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: foreground,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '$completed of $total done',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _message,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: foreground.withValues(alpha: 0.88),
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

class _ChecklistHeader extends StatelessWidget {
  const _ChecklistHeader({required this.completed, required this.total});

  final int completed;
  final int total;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Daily checklist',
          style: theme.textTheme.titleLarge?.copyWith(color: scheme.onSurface),
        ),
        const SizedBox(height: 4),
        Text(
          completed >= total
              ? 'Everything is checked off.'
              : 'Tap a habit to mark it done.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _HabitChecklistCard extends StatelessWidget {
  const _HabitChecklistCard({
    required this.habit,
    required this.done,
    required this.onToggle,
  });

  final Habit habit;
  final bool done;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Brightness brightness = theme.brightness;
    final Color accentContainer = habit.accent.container(brightness);
    final Color accentOn = habit.accent.onContainer(brightness);
    final Color background = done
        ? Color.alphaBlend(
            accentContainer.withValues(
              alpha: brightness == Brightness.light ? 0.55 : 0.32,
            ),
            scheme.surfaceContainerLow,
          )
        : scheme.surfaceContainerLow;
    final String status = done ? 'Completed' : 'Not completed';
    final String cue = habit.cue.isEmpty ? '' : ' ${habit.cue}.';

    return Semantics(
      button: true,
      toggled: done,
      label: '${habit.name}. $status.$cue',
      onTap: onToggle,
      excludeSemantics: true,
      child: Material(
        color: background,
        animationDuration: const Duration(milliseconds: 220),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: done
                ? Colors.transparent
                : scheme.outlineVariant.withValues(alpha: 0.6),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onToggle,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: <Widget>[
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOut,
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: done ? accentOn : accentContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    habit.icon,
                    size: 24,
                    color: done ? accentContainer : accentOn,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        habit.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (habit.cue.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 2),
                        Text(
                          habit.cue,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOut,
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: done ? accentOn : Colors.transparent,
                    shape: BoxShape.circle,
                    border: done
                        ? null
                        : Border.all(color: scheme.outline, width: 2),
                  ),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    transitionBuilder: (
                      Widget child,
                      Animation<double> animation,
                    ) {
                      return ScaleTransition(
                        scale: animation,
                        child: FadeTransition(opacity: animation, child: child),
                      );
                    },
                    child: done
                        ? Icon(
                            Icons.check_rounded,
                            key: ValueKey<String>('done-${habit.id}'),
                            size: 22,
                            color: accentContainer,
                          )
                        : SizedBox(
                            key: ValueKey<String>('open-${habit.id}'),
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
