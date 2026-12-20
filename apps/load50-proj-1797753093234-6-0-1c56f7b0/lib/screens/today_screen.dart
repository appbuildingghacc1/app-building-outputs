import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_controller.dart';
import '../state/habit_scope.dart';
import '../theme.dart';
import '../utils/dates.dart';
import '../widgets/common.dart';
import '../widgets/habit_editor_sheet.dart';

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  late DateTime _today;
  late DateTime _selectedDate;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final today = HabitScope.of(context).today;
      _today = today;
      _selectedDate = today;
      _initialized = true;
    }
  }

  bool get _isToday => isSameDate(_selectedDate, _today);

  void _selectDate(DateTime date) {
    if (date.isAfter(_today)) {
      return;
    }
    HapticFeedback.selectionClick();
    setState(() => _selectedDate = dateOnly(date));
  }

  void _shiftWeek(int weeks) {
    final currentWeekStart = startOfWeek(_today);
    final selectedWeekStart = startOfWeek(_selectedDate);
    if (weeks > 0) {
      final targetWeekStart = addDays(selectedWeekStart, weeks * 7);
      if (targetWeekStart.isAfter(currentWeekStart)) {
        return;
      }
    }
    final target = addDays(_selectedDate, weeks * 7);
    HapticFeedback.selectionClick();
    setState(() {
      _selectedDate = target.isAfter(_today) ? _today : target;
    });
  }

  void _backToToday() {
    HapticFeedback.selectionClick();
    setState(() => _selectedDate = _today);
  }

  Future<void> _openEditor() {
    return showHabitEditor(context, HabitScope.of(context));
  }

  void _toggleHabit(Habit habit) {
    final controller = HabitScope.of(context);
    final nowDone = controller.toggle(habit.id, _selectedDate);
    if (!nowDone) {
      HapticFeedback.selectionClick();
      return;
    }
    HapticFeedback.mediumImpact();
    final snapshot = controller.snapshotFor(_selectedDate);
    if (snapshot.scheduled > 0 && snapshot.completed == snapshot.scheduled) {
      HapticFeedback.heavyImpact();
      final message = _isToday
          ? 'All done for today. Nicely done.'
          : 'All done for ${formatShortDate(_selectedDate)}. Nicely done.';
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
  }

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

  String _habitSubtitle(HabitController controller, Habit habit) {
    final parts = <String>[habit.time.label, habit.scheduleLabel];
    final streak = controller.currentStreak(
      habit,
      asOf: _selectedDate,
      graceForToday: _isToday,
    );
    if (streak > 0) {
      parts.add('$streak-day streak');
    }
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final texts = context.texts;
    final controller = HabitScope.of(context);
    final selected = _selectedDate;
    final habits = controller.activeHabitsFor(selected);
    final scheduled = habits.length;
    final completed = habits
        .where((habit) => controller.isDone(habit.id, selected))
        .length;
    final hasAnyHabits = controller.habits.isNotEmpty;
    final weekStart = startOfWeek(selected);
    final snapshots = [
      for (var i = 0; i < 7; i++) controller.snapshotFor(addDays(weekStart, i)),
    ];
    final canGoNext = weekStart.isBefore(startOfWeek(_today));

    return CustomScrollView(
      key: const PageStorageKey<String>('today-scroll'),
      slivers: [
        const SliverAppBar.large(title: Text('Today')),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          sliver: SliverList.list(
            children: [
              const _BrandLine(),
              const SizedBox(height: 12),
              Text(
                _greeting(),
                style: texts.headlineMedium?.copyWith(
                  color: colors.onSurface,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _isToday
                    ? 'A small checklist for a lighter day.'
                    : 'A look back at ${formatFullDate(selected)}.',
                style: texts.bodyLarge?.copyWith(
                  color: colors.onSurfaceVariant,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 20),
              _WeekStrip(
                weekStart: weekStart,
                selectedDate: selected,
                today: _today,
                snapshots: snapshots,
                canGoNext: canGoNext,
                onSelect: _selectDate,
                onPrevious: () => _shiftWeek(-1),
                onNext: () => _shiftWeek(1),
              ),
              if (!_isToday) ...[
                const SizedBox(height: 12),
                _PastDayBanner(date: selected, onBackToToday: _backToToday),
              ],
              const SizedBox(height: 20),
              _DaySummaryCard(
                isToday: _isToday,
                scheduled: scheduled,
                completed: completed,
              ),
              const SizedBox(height: 24),
              SectionHeader(
                title: 'Daily checklist',
                trailing: scheduled == 0
                    ? null
                    : '$completed of $scheduled done',
              ),
              const SizedBox(height: 12),
              if (habits.isEmpty) ...[
                if (!hasAnyHabits)
                  EmptyStateCard(
                    icon: Icons.checklist_rounded,
                    title: 'Start your first habit',
                    message:
                        'Choose one small thing you want to repeat each day. '
                        'It will show up right here on your checklist.',
                    action: FilledButton.icon(
                      onPressed: _openEditor,
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Add your first habit'),
                    ),
                  )
                else ...[
                  const EmptyStateCard(
                    icon: Icons.weekend_outlined,
                    title: 'A free day',
                    message:
                        'No habits are scheduled for this day. Enjoy the pause, '
                        'or add something new to your routine.',
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _openEditor,
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('New habit'),
                    ),
                  ),
                ],
              ] else ...[
                for (final habit in habits)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _HabitChecklistCard(
                      habit: habit,
                      subtitle: _habitSubtitle(controller, habit),
                      done: controller.isDone(habit.id, selected),
                      onTap: () => _toggleHabit(habit),
                    ),
                  ),
                const SizedBox(height: 6),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _openEditor,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('New habit'),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Tap a habit to check it off. Tap again to undo.',
                  textAlign: TextAlign.center,
                  style: texts.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _BrandLine extends StatelessWidget {
  const _BrandLine();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final texts = context.texts;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: colors.primary,
              borderRadius: BorderRadius.circular(9),
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.task_alt_rounded,
              size: 18,
              color: colors.onPrimary,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          'Load 6-0',
          style: texts.titleMedium?.copyWith(
            color: colors.primary,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.2,
          ),
        ),
      ],
    );
  }
}

class _WeekStrip extends StatelessWidget {
  const _WeekStrip({
    required this.weekStart,
    required this.selectedDate,
    required this.today,
    required this.snapshots,
    required this.canGoNext,
    required this.onSelect,
    required this.onPrevious,
    required this.onNext,
  });

  final DateTime weekStart;
  final DateTime selectedDate;
  final DateTime today;
  final List<DaySnapshot> snapshots;
  final bool canGoNext;
  final ValueChanged<DateTime> onSelect;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final texts = context.texts;
    return Container(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 10),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: onPrevious,
                tooltip: 'Previous week',
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              Expanded(
                child: Text(
                  formatWeekRange(weekStart),
                  textAlign: TextAlign.center,
                  style: texts.titleMedium?.copyWith(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              IconButton(
                onPressed: canGoNext ? onNext : null,
                tooltip: 'Next week',
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 1),
                    child: _DayCell(
                      date: addDays(weekStart, i),
                      snapshot: snapshots[i],
                      selected: isSameDate(addDays(weekStart, i), selectedDate),
                      isToday: isSameDate(addDays(weekStart, i), today),
                      isFuture: addDays(weekStart, i).isAfter(today),
                      onTap: () => onSelect(addDays(weekStart, i)),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.date,
    required this.snapshot,
    required this.selected,
    required this.isToday,
    required this.isFuture,
    required this.onTap,
  });

  final DateTime date;
  final DaySnapshot snapshot;
  final bool selected;
  final bool isToday;
  final bool isFuture;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final texts = context.texts;
    final semantic = context.semanticColors;
    final background = selected
        ? colors.primary
        : (isToday
              ? colors.primaryContainer.withValues(alpha: 0.42)
              : Colors.transparent);
    final foreground = selected ? colors.onPrimary : colors.onSurface;
    final weekdayColor = selected
        ? colors.onPrimary.withValues(alpha: 0.86)
        : colors.onSurfaceVariant;
    final trackColor = selected
        ? colors.onPrimary.withValues(alpha: 0.25)
        : colors.outlineVariant.withValues(alpha: 0.5);
    final fillColor = selected
        ? colors.onPrimary
        : (snapshot.isPerfect ? semantic.success : colors.primary);
    final status = snapshot.scheduled == 0
        ? 'No habits scheduled'
        : '${snapshot.completed} of ${snapshot.scheduled} habits complete';
    final label =
        '${weekdayLong(date.weekday)}, '
        '${monthLong(date.month)} ${date.day}'
        '${isToday ? ', today' : ''}. $status';

    return Semantics(
      button: true,
      enabled: !isFuture,
      selected: selected,
      label: label,
      child: ExcludeSemantics(
        child: Opacity(
          opacity: isFuture ? 0.38 : 1,
          child: Material(
            color: background,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: isToday && !selected
                  ? BorderSide(color: colors.primary, width: 1.5)
                  : BorderSide.none,
            ),
            child: InkWell(
              onTap: isFuture ? null : onTap,
              customBorder: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 72),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 8,
                    horizontal: 1,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        weekdayInitial(date.weekday),
                        style: texts.labelSmall?.copyWith(
                          color: weekdayColor,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${date.day}',
                        style: texts.titleMedium?.copyWith(
                          color: foreground,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 6),
                      MiniProgressBar(
                        value: snapshot.ratio,
                        trackColor: trackColor,
                        fillColor: fillColor,
                        width: 20,
                        height: 4,
                      ),
                    ],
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

class _PastDayBanner extends StatelessWidget {
  const _PastDayBanner({required this.date, required this.onBackToToday});

  final DateTime date;
  final VoidCallback onBackToToday;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final texts = context.texts;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 6, 8, 6),
      decoration: BoxDecoration(
        color: colors.secondaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 4,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.history_rounded,
                size: 20,
                color: colors.onSecondaryContainer,
              ),
              const SizedBox(width: 8),
              Text(
                'Viewing ${formatShortDate(date)}',
                style: texts.labelLarge?.copyWith(
                  color: colors.onSecondaryContainer,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          TextButton(
            onPressed: onBackToToday,
            style: TextButton.styleFrom(
              foregroundColor: colors.onSecondaryContainer,
            ),
            child: const Text('Back to today'),
          ),
        ],
      ),
    );
  }
}

class _DaySummaryCard extends StatelessWidget {
  const _DaySummaryCard({
    required this.isToday,
    required this.scheduled,
    required this.completed,
  });

  final bool isToday;
  final int scheduled;
  final int completed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final texts = context.texts;
    final semantic = context.semanticColors;
    final ratio = scheduled == 0 ? 0.0 : completed / scheduled;
    final allDone = scheduled > 0 && completed == scheduled;
    final background = allDone
        ? semantic.successContainer
        : colors.surfaceContainerHigh;
    final foreground = allDone ? semantic.onSuccessContainer : colors.onSurface;
    final supporting = allDone
        ? semantic.onSuccessContainer.withValues(alpha: 0.84)
        : colors.onSurfaceVariant;
    final ringColor = allDone ? semantic.success : colors.primary;
    final trackColor = allDone
        ? semantic.onSuccessContainer.withValues(alpha: 0.14)
        : colors.outlineVariant.withValues(alpha: 0.45);
    final percentage = (ratio * 100).round();

    final IconData icon;
    final String eyebrow;
    final String title;
    final String subtitle;
    if (scheduled == 0) {
      icon = Icons.weekend_outlined;
      eyebrow = 'REST DAY';
      title = 'Nothing scheduled';
      subtitle =
          'No habits are planned for this day. Add one or choose another day.';
    } else if (allDone) {
      icon = Icons.task_alt_rounded;
      eyebrow = isToday ? 'TODAY' : 'CHECKLIST';
      title = isToday ? 'All done for today' : 'All done for that day';
      subtitle = isToday
          ? 'Every habit is checked off. Enjoy the rest of your day.'
          : 'Every habit was checked off. Nicely done.';
    } else if (completed == 0) {
      icon = Icons.track_changes_rounded;
      eyebrow = isToday ? "TODAY'S PROGRESS" : 'PROGRESS';
      title = 'A fresh start';
      subtitle = 'Pick one small habit and check it off when it is done.';
    } else {
      icon = Icons.trending_up_rounded;
      eyebrow = isToday ? "TODAY'S PROGRESS" : 'PROGRESS';
      title = '$completed of $scheduled complete';
      subtitle = 'Steady wins. Keep going at your own pace.';
    }

    final ring = DayProgressRing(
      value: ratio,
      color: ringColor,
      trackColor: trackColor,
      textColor: foreground,
      size: 96,
      semanticsLabel: scheduled == 0
          ? 'No habits scheduled'
          : '$completed of $scheduled habits complete, $percentage percent',
    );

    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: ringColor),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                eyebrow,
                style: texts.labelMedium?.copyWith(
                  color: ringColor,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          title,
          style: texts.headlineSmall?.copyWith(
            color: foreground,
            fontWeight: FontWeight.w800,
            height: 1.15,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: texts.bodyMedium?.copyWith(color: supporting, height: 1.4),
        ),
      ],
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: allDone
              ? semantic.success.withValues(alpha: 0.25)
              : colors.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final useStacked =
              MediaQuery.textScalerOf(context).scale(1) > 1.25 ||
              constraints.maxWidth < 320;
          if (useStacked) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [ring, const SizedBox(height: 16), copy],
            );
          }
          return Row(
            children: [
              ring,
              const SizedBox(width: 18),
              Expanded(child: copy),
            ],
          );
        },
      ),
    );
  }
}

class _HabitChecklistCard extends StatelessWidget {
  const _HabitChecklistCard({
    required this.habit,
    required this.subtitle,
    required this.done,
    required this.onTap,
  });

  final Habit habit;
  final String subtitle;
  final bool done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final texts = context.texts;
    final cardColor = done
        ? Color.alphaBlend(
            colors.primary.withValues(alpha: 0.07),
            colors.surfaceContainerLow,
          )
        : colors.surfaceContainerLow;
    return Semantics(
      button: true,
      checked: done,
      label: '${habit.name}. ${habit.time.label}, ${habit.scheduleLabel}',
      value: done ? 'Done' : 'Not done',
      onTap: onTap,
      child: ExcludeSemantics(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: done
                  ? colors.primary.withValues(alpha: 0.36)
                  : colors.outlineVariant.withValues(alpha: 0.55),
            ),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                child: Row(
                  children: [
                    HabitIconBadge(icon: habit.icon, color: habit.color),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            habit.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: texts.titleMedium?.copyWith(
                              color: colors.onSurface,
                              fontWeight: FontWeight.w700,
                              height: 1.25,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            subtitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: texts.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    _CheckMark(done: done),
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

class _CheckMark extends StatelessWidget {
  const _CheckMark({required this.done});

  final bool done;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: done ? colors.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: done ? colors.primary : colors.outline,
          width: 2,
        ),
        boxShadow: done
            ? [
                BoxShadow(
                  color: colors.primary.withValues(alpha: 0.26),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ]
            : null,
      ),
      alignment: Alignment.center,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 180),
        transitionBuilder: (child, animation) {
          return ScaleTransition(scale: animation, child: child);
        },
        child: done
            ? Icon(
                Icons.check_rounded,
                key: const ValueKey<bool>(true),
                size: 24,
                color: colors.onPrimary,
              )
            : const SizedBox.shrink(key: ValueKey<bool>(false)),
      ),
    );
  }
}
