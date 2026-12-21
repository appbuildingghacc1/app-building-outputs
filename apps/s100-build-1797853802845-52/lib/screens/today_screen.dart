import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../utils/date_utils.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_form_sheet.dart';
import '../widgets/progress_ring.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (BuildContext context, Widget? child) {
        final List<Habit> habits = store.habits;
        return CustomScrollView(
          key: const PageStorageKey<String>('today-scroll'),
          slivers: <Widget>[
            const SliverAppBar.large(title: Text('Today')),
            if (habits.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.checklist_rounded,
                  title: 'Your checklist starts here',
                  message:
                      'Add a small habit you can repeat most days. One gentle step is enough.',
                  actionLabel: 'Add your first habit',
                  onAction: () => openAddHabitSheet(context, store),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                sliver: SliverList(
                  delegate: SliverChildListDelegate(<Widget>[
                    _TodayHero(store: store),
                    const SizedBox(height: 24),
                    _ChecklistHeader(store: store),
                    ..._buildGroups(context),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () => openAddHabitSheet(context, store),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Add a habit'),
                      ),
                    ),
                  ]),
                ),
              ),
          ],
        );
      },
    );
  }

  List<Widget> _buildGroups(BuildContext context) {
    final List<Widget> children = <Widget>[];
    for (final HabitPeriod period in HabitPeriod.values) {
      final List<Habit> group = store.habits
          .where((Habit habit) => habit.period == period)
          .toList(growable: false);
      if (group.isEmpty) continue;
      final int done =
          group.where((Habit habit) => habit.isCompletedOn(store.today)).length;
      children
          .add(_PeriodHeader(period: period, done: done, total: group.length));
      for (final Habit habit in group) {
        children.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _HabitChecklistTile(
              habit: habit,
              checked: habit.isCompletedOn(store.today),
              onToggle: () => _toggle(context, habit),
            ),
          ),
        );
      }
    }
    return children;
  }

  void _toggle(BuildContext context, Habit habit) {
    final bool wasAllDone = store.allDoneToday;
    final bool nowDone = store.toggleHabit(habit.id);
    if (nowDone && store.allDoneToday && !wasAllDone) {
      HapticFeedback.mediumImpact();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('All done for today. Enjoy the calm.')),
        );
    } else {
      HapticFeedback.lightImpact();
    }
  }
}

class _TodayHero extends StatelessWidget {
  const _TodayHero({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final SuccessColors success = SuccessColors.of(context);
    final bool allDone = store.allDoneToday;
    final int completed = store.completedToday;
    final int total = store.totalToday;

    final Color background =
        allDone ? success.successContainer : scheme.primaryContainer;
    final Color foreground =
        allDone ? success.onSuccessContainer : scheme.onPrimaryContainer;
    final Color ringColor = allDone ? success.success : scheme.primary;
    final Color trackColor = foreground.withValues(alpha: 0.14);

    final String message;
    if (allDone) {
      message = 'All done for today. Take a moment to enjoy it.';
    } else if (completed == 0) {
      message = 'Pick one small habit and begin gently.';
    } else if (store.remainingToday == 1) {
      message = 'One habit left. You are almost there.';
    } else {
      message = '${store.remainingToday} to go. Keep it light and steady.';
    }

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Stack(
        children: <Widget>[
          Positioned(
            right: -42,
            top: -52,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                color: foreground.withValues(alpha: 0.06),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            left: -34,
            bottom: -62,
            child: Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                color: foreground.withValues(alpha: 0.05),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: foreground.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(100),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(Icons.calendar_today_rounded,
                                size: 14, color: foreground),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                formatShortDate(store.today),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: foreground,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        greetingForHour(DateTime.now().hour),
                        style: theme.textTheme.headlineSmall
                            ?.copyWith(color: foreground),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        message,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: foreground.withValues(alpha: 0.86),
                          height: 1.35,
                        ),
                      ),
                      if (store.topStreak > 1) ...<Widget>[
                        const SizedBox(height: 12),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              Icons.local_fire_department_rounded,
                              size: 18,
                              color: foreground,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                '${store.topStreak}-day best streak',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: foreground,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                ProgressRing(
                  value: store.todayProgress,
                  color: ringColor,
                  trackColor: trackColor,
                  size: 92,
                  strokeWidth: 9,
                  semanticsLabel:
                      '$completed of $total habits complete for today',
                  center: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      SizedBox(
                        width: 52,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '${(store.todayProgress * 100).round()}%',
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: foreground,
                              fontWeight: FontWeight.w800,
                              height: 1,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'done',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: foreground.withValues(alpha: 0.82),
                        ),
                      ),
                    ],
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

class _ChecklistHeader extends StatelessWidget {
  const _ChecklistHeader({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final SuccessColors success = SuccessColors.of(context);
    final bool allDone = store.allDoneToday;
    final Color background =
        allDone ? success.successContainer : scheme.secondaryContainer;
    final Color foreground =
        allDone ? success.onSuccessContainer : scheme.onSecondaryContainer;

    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            'Daily checklist',
            style:
                theme.textTheme.titleLarge?.copyWith(color: scheme.onSurface),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(100),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                allDone ? Icons.check_circle_rounded : Icons.checklist_rounded,
                size: 16,
                color: foreground,
              ),
              const SizedBox(width: 6),
              Text(
                allDone
                    ? 'All done'
                    : '${store.completedToday} of ${store.totalToday}',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PeriodHeader extends StatelessWidget {
  const _PeriodHeader({
    required this.period,
    required this.done,
    required this.total,
  });

  final HabitPeriod period;
  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 8),
      child: Row(
        children: <Widget>[
          Icon(period.icon, size: 18, color: scheme.primary),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              period.label.toUpperCase(),
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.9,
              ),
            ),
          ),
          Text(
            '$done of $total',
            style: theme.textTheme.labelMedium
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _HabitChecklistTile extends StatelessWidget {
  const _HabitChecklistTile({
    required this.habit,
    required this.checked,
    required this.onToggle,
  });

  final Habit habit;
  final bool checked;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color accent = AppTheme.accentFor(habit.accent, theme.brightness);
    final Color targetColor = checked
        ? scheme.primaryContainer.withValues(alpha: 0.55)
        : scheme.surfaceContainerLow;
    final String semanticsLabel =
        '${habit.title}.${habit.note.isEmpty ? '' : ' ${habit.note}.'} ${checked ? 'Done' : 'Not done'}';

    return Semantics(
      button: true,
      checked: checked,
      label: semanticsLabel,
      onTap: onToggle,
      child: ExcludeSemantics(
        child: TweenAnimationBuilder<Color?>(
          tween: ColorTween(begin: targetColor, end: targetColor),
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          builder: (BuildContext context, Color? color, Widget? child) {
            return Material(
              color: color ?? targetColor,
              borderRadius: BorderRadius.circular(18),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onToggle,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: checked
                          ? scheme.primary.withValues(alpha: 0.35)
                          : scheme.outlineVariant.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Row(
                    children: <Widget>[
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color:
                              accent.withValues(alpha: checked ? 0.22 : 0.14),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(habit.icon, size: 22, color: accent),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              habit.title,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: scheme.onSurface,
                                fontWeight: FontWeight.w600,
                                height: 1.25,
                              ),
                            ),
                            if (habit.note.isNotEmpty) ...<Widget>[
                              const SizedBox(height: 2),
                              Text(
                                habit.note,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: checked ? scheme.primary : Colors.transparent,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: checked ? scheme.primary : scheme.outline,
                            width: 2,
                          ),
                        ),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 180),
                          transitionBuilder:
                              (Widget child, Animation<double> animation) {
                            return ScaleTransition(
                                scale: animation, child: child);
                          },
                          child: checked
                              ? Icon(
                                  Icons.check_rounded,
                                  key: const ValueKey<String>('checked'),
                                  size: 18,
                                  color: scheme.onPrimary,
                                )
                              : const SizedBox(
                                  key: ValueKey<String>('unchecked'),
                                  width: 0,
                                  height: 0,
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
