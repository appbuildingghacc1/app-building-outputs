import 'package:flutter/material.dart';

import '../app_state.dart';

class JourneyScreen extends StatelessWidget {
  const JourneyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return CustomScrollView(
      key: const PageStorageKey('journey-scroll'),
      slivers: [
        const SliverAppBar.large(title: Text('Your journey')),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          sliver: SliverList.list(
            children: [
              Text(
                'Small steps, mapped across ninety days. Progress, not perfection.',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              _JourneyStats(state: state),
              const SizedBox(height: 24),
              _NinetyDayMap(state: state),
              const SizedBox(height: 24),
              _RecentDays(state: state),
              const SizedBox(height: 24),
              _JourneyNote(state: state),
            ],
          ),
        ),
      ],
    );
  }
}

class _JourneyStats extends StatelessWidget {
  const _JourneyStats({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final currentStreak = state.currentStreak;
    final bestStreak = state.bestStreak;

    String days(int value) => '$value ${value == 1 ? 'day' : 'days'}';

    return Table(
      columnWidths: const {
        0: FlexColumnWidth(),
        1: FlexColumnWidth(),
      },
      defaultVerticalAlignment: TableCellVerticalAlignment.fill,
      children: [
        TableRow(
          children: [
            Padding(
              padding: const EdgeInsets.only(right: 6, bottom: 6),
              child: _StatCard(
                icon: Icons.local_fire_department_rounded,
                label: 'Current streak',
                value: days(currentStreak),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 6, bottom: 6),
              child: _StatCard(
                icon: Icons.emoji_events_rounded,
                label: 'Best streak',
                value: days(bestStreak),
              ),
            ),
          ],
        ),
        TableRow(
          children: [
            Padding(
              padding: const EdgeInsets.only(right: 6, top: 6),
              child: _StatCard(
                icon: Icons.event_available_rounded,
                label: 'Check-ins',
                value: '${state.checkInCount}',
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 6, top: 6),
              child: _StatCard(
                icon: Icons.trending_up_rounded,
                label: 'Follow-through',
                value: '${(state.averageCompletion * 100).round()}%',
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Semantics(
      container: true,
      label: '$label: $value',
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: scheme.outlineVariant.withValues(alpha: 0.45),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: scheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 20, color: scheme.onSecondaryContainer),
              ),
              const SizedBox(height: 12),
              Text(
                label,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  height: 1.1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NinetyDayMap extends StatelessWidget {
  const _NinetyDayMap({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  'The 90-day map',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Day ${state.currentDay}',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Each square is one day. ${state.checkInCount} check-ins so far.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          Semantics(
            container: true,
            label:
                '90-day progress map. Day ${state.currentDay} of ${AppState.totalDays}. '
                '${state.checkInCount} check-ins, ${state.missedDayCount} missed days, '
                '${AppState.totalDays - state.currentDay} days ahead.',
            child: ExcludeSemantics(child: _DayGrid(state: state)),
          ),
          const SizedBox(height: 20),
          Divider(
            height: 1,
            color: scheme.outlineVariant.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          const _MapLegend(),
        ],
      ),
    );
  }
}

class _DayGrid extends StatelessWidget {
  const _DayGrid({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const columns = 9;
        const spacing = 6.0;
        final cellSize =
            ((constraints.maxWidth - spacing * (columns - 1)) / columns)
                .floorToDouble();

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (var day = 1; day <= AppState.totalDays; day++)
              SizedBox(
                width: cellSize,
                height: cellSize,
                child: _DayCell(state: state, day: day),
              ),
          ],
        );
      },
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({required this.state, required this.day});

  final AppState state;
  final int day;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isToday = day == state.currentDay;
    final isFuture = day > state.currentDay;
    final missed = state.isDayMissed(day);
    final finished = state.isDayFinished(day);
    final completion = state.completionForDay(day);

    Color fill;
    IconData? icon;
    Color? iconColor;

    if (isFuture) {
      fill = scheme.surfaceContainerHighest;
    } else if (missed) {
      fill = scheme.errorContainer;
      icon = Icons.close_rounded;
      iconColor = scheme.onErrorContainer;
    } else if (completion >= 0.95) {
      fill = scheme.primary;
      icon = Icons.check_rounded;
      iconColor = scheme.onPrimary;
    } else if (completion >= 0.6) {
      fill = Color.alphaBlend(
        scheme.primary.withValues(alpha: 0.72),
        scheme.surfaceContainerLow,
      );
    } else if (completion > 0) {
      fill = Color.alphaBlend(
        scheme.primary.withValues(alpha: 0.38),
        scheme.surfaceContainerLow,
      );
    } else if (finished) {
      fill = scheme.secondaryContainer;
    } else {
      fill = scheme.surface;
    }

    return Container(
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(9),
        border: isToday ? Border.all(color: scheme.onSurface, width: 2) : null,
      ),
      alignment: Alignment.center,
      child: icon == null ? null : Icon(icon, size: 15, color: iconColor),
    );
  }
}

class _MapLegend extends StatelessWidget {
  const _MapLegend();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    Widget swatch({
      Color? color,
      Widget? child,
      BoxBorder? border,
    }) {
      return Container(
        width: 16,
        height: 16,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(5),
          border: border,
        ),
        child: child,
      );
    }

    final todaySwatch = swatch(
      color: scheme.surface,
      border: Border.all(color: scheme.onSurface, width: 1.8),
    );

    return Wrap(
      spacing: 12,
      runSpacing: 10,
      children: [
        _LegendItem(
          swatch: swatch(
            color: scheme.primary,
            child: Icon(Icons.check_rounded, size: 11, color: scheme.onPrimary),
          ),
          label: 'Complete',
        ),
        _LegendItem(
          swatch: swatch(
            color: Color.alphaBlend(
              scheme.primary.withValues(alpha: 0.72),
              scheme.surfaceContainerLow,
            ),
          ),
          label: 'Partial',
        ),
        _LegendItem(
          swatch: swatch(
            color: scheme.errorContainer,
            child: Icon(
              Icons.close_rounded,
              size: 10,
              color: scheme.onErrorContainer,
            ),
          ),
          label: 'Missed',
        ),
        _LegendItem(swatch: todaySwatch, label: 'Today'),
        _LegendItem(
          swatch: swatch(color: scheme.surfaceContainerHighest),
          label: 'Ahead',
        ),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.swatch, required this.label});

  final Widget swatch;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        swatch,
        const SizedBox(width: 6),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _RecentDays extends StatelessWidget {
  const _RecentDays({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final days = state.recentDays.reversed.toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recent days',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: scheme.outlineVariant.withValues(alpha: 0.45),
            ),
          ),
          child: Column(
            children: [
              for (var index = 0; index < days.length; index++) ...[
                if (index > 0)
                  Divider(
                    height: 1,
                    indent: 16,
                    endIndent: 16,
                    color: scheme.outlineVariant.withValues(alpha: 0.45),
                  ),
                _RecentDayRow(state: state, day: days[index]),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _RecentDayRow extends StatelessWidget {
  const _RecentDayRow({required this.state, required this.day});

  final AppState state;
  final int day;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isToday = day == state.currentDay;
    final date = state.dateForDay(day);
    final finished = state.isDayFinished(day);
    final missed = state.isDayMissed(day);
    final done = state.doneForDay(day);
    final planned = state.plannedForDay(day);

    late final Color leadingBackground;
    late final Color leadingForeground;
    late final IconData leadingIcon;

    if (finished) {
      leadingBackground = scheme.primaryContainer;
      leadingForeground = scheme.onPrimaryContainer;
      leadingIcon = Icons.check_rounded;
    } else if (missed) {
      leadingBackground = scheme.errorContainer;
      leadingForeground = scheme.onErrorContainer;
      leadingIcon = Icons.close_rounded;
    } else {
      leadingBackground = scheme.secondaryContainer;
      leadingForeground = scheme.onSecondaryContainer;
      leadingIcon = Icons.timelapse_rounded;
    }

    late final String status;
    late final Color statusBackground;
    late final Color statusForeground;
    if (isToday && !finished) {
      status = '$done of $planned';
      statusBackground = scheme.primaryContainer;
      statusForeground = scheme.onPrimaryContainer;
    } else if (finished) {
      status = isToday ? 'Saved' : '$done of $planned';
      statusBackground = scheme.surfaceContainerHighest;
      statusForeground = scheme.onSurfaceVariant;
    } else {
      status = 'Missed';
      statusBackground = scheme.errorContainer;
      statusForeground = scheme.onErrorContainer;
    }

    final title = isToday ? 'Today' : 'Day $day';
    final subtitle = isToday
        ? 'Day ${state.currentDay} · ${formatShortDate(date)}'
        : formatShortDate(date);
    final semanticsStatus = isToday && !finished
        ? '$done of $planned habits done. In progress.'
        : finished
            ? 'Check-in saved with $done of $planned habits done.'
            : 'No check-in.';

    return Semantics(
      container: true,
      label: '$title, $subtitle. $semanticsStatus',
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: leadingBackground,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  leadingIcon,
                  size: 20,
                  color: leadingForeground,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: statusBackground,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  status,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: statusForeground,
                    fontWeight: FontWeight.w700,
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

class _JourneyNote extends StatelessWidget {
  const _JourneyNote({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: scheme.surface.withValues(alpha: 0.62),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.eco_outlined,
              size: 24,
              color: scheme.onSecondaryContainer,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'A gentle observation',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: scheme.onSecondaryContainer,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  state.journeyNote,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSecondaryContainer,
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
