import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../utils/dates.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({
    super.key,
    required this.store,
    required this.onAddHabit,
  });

  final HabitStore store;
  final VoidCallback onAddHabit;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (BuildContext context, Widget? child) {
        final DateTime today = DateTime.now();
        final List<Habit> habits = store.habits;
        final int done = store.doneToday;

        return Scaffold(
          appBar: AppBar(title: const Text('Today')),
          body: habits.isEmpty
              ? _EmptyToday(onAddHabit: onAddHabit)
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  children: <Widget>[
                    _TodaySummary(
                      done: done,
                      total: habits.length,
                      today: today,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Daily checklist',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    for (final Habit habit in habits)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _HabitTile(
                          habit: habit,
                          today: today,
                          store: store,
                        ),
                      ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: onAddHabit,
                      icon: const Icon(Icons.add),
                      label: const Text('New habit'),
                    ),
                  ],
                ),
        );
      },
    );
  }
}

class _TodaySummary extends StatelessWidget {
  const _TodaySummary({
    required this.done,
    required this.total,
    required this.today,
  });

  final int done;
  final int total;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final double fraction = total == 0 ? 0 : done / total;
    final bool allDone = total > 0 && done == total;
    final int remaining = total - done;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: scheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              greetingFor(DateTime.now()),
              style: theme.textTheme.titleMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              formatLongDate(today),
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 20),
            Text.rich(
              TextSpan(
                children: <InlineSpan>[
                  TextSpan(
                    text: '$done',
                    style: theme.textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: scheme.primary,
                    ),
                  ),
                  TextSpan(
                    text: ' of $total done',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: fraction,
                minHeight: 10,
                backgroundColor: scheme.surfaceContainerHighest,
                color: scheme.primary,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(
                  allDone ? Icons.check_circle : Icons.pending_outlined,
                  size: 18,
                  color: allDone ? scheme.tertiary : scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    allDone
                        ? 'All done for today. Nice work.'
                        : remaining == 1
                            ? 'One habit left to check off.'
                            : '$remaining habits left to check off.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: allDone
                          ? scheme.tertiary
                          : scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HabitTile extends StatelessWidget {
  const _HabitTile({
    required this.habit,
    required this.today,
    required this.store,
  });

  final Habit habit;
  final DateTime today;
  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool done = habit.isDoneOn(today);
    final int streak = habit.streakFor(today);
    final Color foreground =
        done ? scheme.onPrimaryContainer : scheme.onSurface;
    final Color muted = done
        ? scheme.onPrimaryContainer.withAlpha(190)
        : scheme.onSurfaceVariant;

    final String subtitle;
    if (done) {
      subtitle = streak > 1 ? '$streak day streak' : 'Checked off today';
    } else if (streak > 0) {
      subtitle = '$streak day streak, keep it going';
    } else {
      subtitle = 'Not checked off yet';
    }

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      color: done ? scheme.primaryContainer : scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: CheckboxListTile(
        value: done,
        onChanged: (_) {
          HapticFeedback.selectionClick();
          store.toggleHabit(habit.id, DateTime.now());
        },
        controlAffinity: ListTileControlAffinity.trailing,
        checkboxShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 6,
        ),
        secondary: CircleAvatar(
          backgroundColor: scheme.surfaceContainerHighest,
          child: Text(
            habit.emoji,
            style: const TextStyle(fontSize: 20),
          ),
        ),
        title: Text(
          habit.name,
          style: theme.textTheme.titleMedium?.copyWith(
            color: foreground,
            decoration: done ? TextDecoration.lineThrough : null,
            decorationColor: muted,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: theme.textTheme.bodyMedium?.copyWith(color: muted),
        ),
      ),
    );
  }
}

class _EmptyToday extends StatelessWidget {
  const _EmptyToday({required this.onAddHabit});

  final VoidCallback onAddHabit;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.checklist_rounded,
                size: 48,
                color: scheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Start your first habit',
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Add one small habit and check it off today.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onAddHabit,
              icon: const Icon(Icons.add),
              label: const Text('Create a habit'),
            ),
          ],
        ),
      ),
    );
  }
}
