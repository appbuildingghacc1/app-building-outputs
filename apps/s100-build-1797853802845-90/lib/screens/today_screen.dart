import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../widgets/common.dart';
import '../widgets/habit_editor_sheet.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final active = state.activeHabits;
    final showEmpty = active.isEmpty && !state.todayFinished;

    return CustomScrollView(
      key: const PageStorageKey('today-scroll'),
      slivers: [
        const SliverAppBar.large(title: Text('Stress 90')),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          sliver: SliverList.list(
            children: [
              if (showEmpty)
                _TodayEmptyState(state: state)
              else ...[
                _DailyOverviewCard(state: state),
                const SizedBox(height: 24),
                _ChecklistHeader(state: state),
                const SizedBox(height: 12),
                for (final habit in active)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _HabitTile(
                      state: state,
                      habit: habit,
                      locked: state.todayFinished,
                    ),
                  ),
                const SizedBox(height: 6),
                const _GentleFootnote(),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _DailyOverviewCard extends StatelessWidget {
  const _DailyOverviewCard({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final finished = state.todayFinished;
    final planned = state.todayPlannedCount;
    final done = state.todayDoneCount;
    final allDone = planned > 0 && done >= planned;

    final headline = finished
        ? 'Today is tucked away.'
        : allDone
            ? 'All steps checked. Let today be enough.'
            : 'A little calmer, every day.';

    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Icon(
                Icons.wb_sunny_outlined,
                size: 18,
                color: scheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                'DAY ${state.currentDay} OF ${AppState.totalDays}',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.onPrimaryContainer,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.9,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          headline,
          style: theme.textTheme.headlineSmall?.copyWith(
            color: scheme.onPrimaryContainer,
            fontWeight: FontWeight.w800,
            height: 1.16,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          formatLongDate(state.today),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onPrimaryContainer.withValues(alpha: 0.84),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );

    final ring = ProgressRing(
      value: state.todayCompletion,
      semanticsLabel: "Today's checklist progress",
      color: scheme.onPrimaryContainer,
      trackColor: scheme.onPrimaryContainer.withValues(alpha: 0.16),
      textColor: scheme.onPrimaryContainer,
      size: 104,
      strokeWidth: 10,
    );

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _BreathRingsPainter(
                  color: scheme.onPrimaryContainer.withValues(alpha: 0.07),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth < 270) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      copy,
                      const SizedBox(height: 20),
                      Align(alignment: Alignment.centerRight, child: ring),
                    ],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: copy),
                    const SizedBox(width: 20),
                    ring,
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _BreathRingsPainter extends CustomPainter {
  const _BreathRingsPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 22;
    final center = Offset(size.width * 0.94, -size.height * 0.04);
    for (final radius in const [110.0, 170.0, 230.0, 290.0]) {
      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(_BreathRingsPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

class _ChecklistHeader extends StatelessWidget {
  const _ChecklistHeader({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final done = state.todayDoneCount;
    final total = state.todayPlannedCount;

    return Row(
      children: [
        Expanded(
          child: Text(
            "Today's checklist",
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            '$done of $total done',
            style: theme.textTheme.labelLarge?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _HabitTile extends StatelessWidget {
  const _HabitTile({
    required this.state,
    required this.habit,
    required this.locked,
  });

  final AppState state;
  final Habit habit;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final done = state.isHabitDoneToday(habit.id);
    final background =
        done ? scheme.primaryContainer : scheme.surfaceContainerLow;
    final foreground = done ? scheme.onPrimaryContainer : scheme.onSurface;
    final muted = done
        ? scheme.onPrimaryContainer.withValues(alpha: 0.82)
        : scheme.onSurfaceVariant;
    final iconBackground = done ? scheme.primary : scheme.secondaryContainer;
    final iconForeground =
        done ? scheme.onPrimary : scheme.onSecondaryContainer;

    void toggle() {
      HapticFeedback.selectionClick();
      state.toggleHabit(habit.id);
    }

    final meta = locked && state.todayFinished
        ? '${habit.slot.label} · Saved'
        : habit.slot.label;

    return Semantics(
      button: true,
      checked: done,
      enabled: !locked,
      label:
          '${habit.title}. ${habit.slot.label}. ${done ? 'Done' : 'Not done'}',
      onTap: locked ? null : toggle,
      child: ExcludeSemantics(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: done
                  ? Colors.transparent
                  : scheme.outlineVariant.withValues(alpha: 0.55),
            ),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: locked ? null : toggle,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: iconBackground,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Icon(
                        habit.icon.icon,
                        color: iconForeground,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            habit.title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: foreground,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (habit.note.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              habit.note,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: muted,
                              ),
                            ),
                          ],
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Icon(
                                habit.slot.icon,
                                size: 15,
                                color: muted,
                              ),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  meta,
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: muted,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      width: 30,
                      height: 30,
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
                          return ScaleTransition(
                              scale: animation, child: child);
                        },
                        child: done
                            ? Icon(
                                Icons.check_rounded,
                                key: ValueKey('done-${habit.id}'),
                                size: 20,
                                color: scheme.onPrimary,
                              )
                            : SizedBox(key: ValueKey('todo-${habit.id}')),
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

class _GentleFootnote extends StatelessWidget {
  const _GentleFootnote();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(
              Icons.favorite_outline_rounded,
              size: 18,
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'A partial day still counts. Listen to what you need.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TodayEmptyState extends StatelessWidget {
  const _TodayEmptyState({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.spa_outlined,
              size: 42,
              color: scheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Your checklist is clear',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Add one small habit for today. You can always add more later.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () {
                HapticFeedback.lightImpact();
                showHabitEditorSheet(context, state);
              },
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add a habit'),
            ),
          ),
        ],
      ),
    );
  }
}
