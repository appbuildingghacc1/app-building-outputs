import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../date_helpers.dart';
import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/feedback.dart';
import '../widgets/habit_sheet.dart';
import '../widgets/progress_ring.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  Future<void> _openAddHabit(BuildContext context) async {
    HapticFeedback.selectionClick();
    final result = await HabitSheet.show(context, store: store);
    if (result != null && context.mounted) {
      showAppSnackBar(context, result.message);
    }
  }

  void _toggle(Habit habit) {
    final wasDone = store.isDone(habit.id);
    store.toggle(habit.id);
    final nowPerfect = store.summaryFor(store.today).isPerfect;
    if (!wasDone && nowPerfect) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.selectionClick();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final today = store.today;
        final summary = store.summaryFor(today);
        final habits = store.habitsOn(today);

        return CustomScrollView(
          key: const PageStorageKey<String>('today-scroll'),
          slivers: <Widget>[
            SliverAppBar.large(
              expandedHeight: largeAppBarHeight(context),
              title: const Text('Today'),
              actions: <Widget>[
                if (habits.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: IconButton.filledTonal(
                      onPressed: () => _openAddHabit(context),
                      tooltip: 'Add habit',
                      icon: const Icon(Icons.add_rounded),
                    ),
                  ),
              ],
            ),
            if (habits.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                  child: EmptyState(
                    emoji: '🌱',
                    title: 'Your day is a blank slate',
                    message:
                        'Add a habit or two, then check them off as you go. Small wins add up.',
                    action: FilledButton.icon(
                      onPressed: () => _openAddHabit(context),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Add your first habit'),
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                sliver: SliverList.list(
                  children: <Widget>[
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        Text(
                          longDate(today),
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: scheme.secondaryContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Icon(
                                Icons.check_circle_rounded,
                                size: 16,
                                color: scheme.onSecondaryContainer,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                'Load 12-0',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: scheme.onSecondaryContainer,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _DailyLoadCard(summary: summary),
                    if (summary.isPerfect) ...<Widget>[
                      const SizedBox(height: 12),
                      const _DayCompleteBanner(),
                    ],
                    for (final part in DayPart.values)
                      ..._buildPartSection(part, habits),
                    const SizedBox(height: 8),
                    Center(
                      child: TextButton.icon(
                        onPressed: () => _openAddHabit(context),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Add another habit'),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  List<Widget> _buildPartSection(DayPart part, List<Habit> habits) {
    final partHabits =
        habits.where((habit) => habit.part == part).toList(growable: false);
    if (partHabits.isEmpty) return const <Widget>[];
    final doneCount =
        partHabits.where((habit) => store.isDone(habit.id)).length;
    return <Widget>[
      _SectionHeader(part: part, done: doneCount, total: partHabits.length),
      for (var i = 0; i < partHabits.length; i++) ...<Widget>[
        if (i > 0) const SizedBox(height: 8),
        _TodayHabitTile(
          habit: partHabits[i],
          done: store.isDone(partHabits[i].id),
          onToggle: () => _toggle(partHabits[i]),
        ),
      ],
    ];
  }
}

class _DailyLoadCard extends StatelessWidget {
  const _DailyLoadCard({required this.summary});

  final DaySummary summary;

  String get _statusLine {
    final remaining = summary.expected - summary.completed;
    if (summary.completed == 0) {
      return 'Nothing checked off yet. Pick one to get rolling.';
    }
    if (remaining == 0) {
      return 'Fully loaded. Every habit is checked off.';
    }
    if (remaining == 1) {
      return '1 habit to go for a fully loaded day.';
    }
    return '$remaining habits to go for a fully loaded day.';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final percent = (summary.ratio * 100).round();
    final semanticsLabel =
        'Daily load: ${summary.completed} of ${summary.expected} habits done, $percent percent. $_statusLine';
    return Semantics(
      container: true,
      label: semanticsLabel,
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: scheme.primary,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Daily load',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.onPrimary.withValues(alpha: 0.86),
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${summary.completed} of ${summary.expected}',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: scheme.onPrimary,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _statusLine,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onPrimary.withValues(alpha: 0.92),
                        height: 1.35,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              ProgressRing(
                value: summary.ratio,
                size: 96,
                strokeWidth: 9,
                color: scheme.onPrimary,
                backgroundColor: scheme.onPrimary.withValues(alpha: 0.24),
                child: Text(
                  '$percent%',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: scheme.onPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DayCompleteBanner extends StatelessWidget {
  const _DayCompleteBanner();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      container: true,
      label: 'Day complete. You cleared your whole checklist.',
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: scheme.successContainer,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: scheme.success.withValues(alpha: 0.28),
            ),
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: scheme.success.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.celebration_rounded,
                  color: scheme.success,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Day complete',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: scheme.onSuccessContainer,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'You cleared your whole checklist.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSuccessContainer,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.part,
    required this.done,
    required this.total,
  });

  final DayPart part;
  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 10),
      child: Row(
        children: <Widget>[
          Icon(part.icon, size: 19, color: scheme.onSurfaceVariant),
          const SizedBox(width: 8),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(part.label, style: theme.textTheme.titleMedium),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: done == total
                  ? scheme.successContainer
                  : scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '$done of $total',
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: done == total
                    ? scheme.onSuccessContainer
                    : scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TodayHabitTile extends StatelessWidget {
  const _TodayHabitTile({
    required this.habit,
    required this.done,
    required this.onToggle,
  });

  final Habit habit;
  final bool done;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accent = HabitPalette.of(habit.colorIndex);
    final accentBackground = accent.withValues(
      alpha: scheme.brightness == Brightness.light ? 0.14 : 0.26,
    );

    return Semantics(
      button: true,
      checked: done,
      label: '${habit.name}, ${done ? 'done' : 'not done'}',
      excludeSemantics: true,
      onTap: onToggle,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: done
              ? scheme.primaryContainer.withValues(alpha: 0.55)
              : scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: done
                ? scheme.primary.withValues(alpha: 0.5)
                : scheme.outlineVariant.withValues(alpha: 0.55),
            width: done ? 1.5 : 1,
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: accentBackground,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      habit.emoji,
                      textScaler: TextScaler.noScaling,
                      style: const TextStyle(fontSize: 24, height: 1.1),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          habit.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: done
                                ? scheme.onSurfaceVariant
                                : scheme.onSurface,
                            decoration:
                                done ? TextDecoration.lineThrough : null,
                            decorationColor: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          done ? 'Done' : 'Tap to check off',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color:
                                done ? scheme.primary : scheme.onSurfaceVariant,
                            fontWeight:
                                done ? FontWeight.w800 : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: done ? scheme.primary : Colors.transparent,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: done ? scheme.primary : scheme.outline,
                        width: 2,
                      ),
                    ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 180),
                      transitionBuilder: (child, animation) {
                        return ScaleTransition(scale: animation, child: child);
                      },
                      child: done
                          ? Icon(
                              Icons.check_rounded,
                              key: const ValueKey<bool>(true),
                              size: 20,
                              color: scheme.onPrimary,
                            )
                          : const SizedBox.shrink(key: ValueKey<bool>(false)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
