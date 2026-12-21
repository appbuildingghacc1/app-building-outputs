import 'package:flutter/material.dart';

import '../state/habit_scope.dart';
import '../state/habit_store.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_tile.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = HabitScope.of(context);
    final theme = Theme.of(context);

    return CustomScrollView(
      slivers: <Widget>[
        const SliverAppBar.large(
          title: Text('Today'),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          sliver: SliverList.list(
            children: <Widget>[
              Text(
                _longDate(DateTime.now()),
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              _ProgressCard(store: store),
              const SizedBox(height: 24),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'Daily checklist',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    '${store.doneToday} of ${store.total}',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (store.isEmpty)
                EmptyState(
                  icon: Icons.checklist_rounded,
                  title: 'A fresh start',
                  message:
                      'Add your first habit and it will show up here every day.',
                  actionLabel: 'Add a habit',
                  onAction: () => showAddHabitSheet(context),
                )
              else ...<Widget>[
                for (final habit in store.habits)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: HabitTile(habit: habit),
                  ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () => showAddHabitSheet(context),
                  icon: const Icon(Icons.add),
                  label: const Text('Add another habit'),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final progress = store.todayProgress;
    final percent = (progress * 100).round();

    final ring = SizedBox(
      width: 112,
      height: 112,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          SizedBox.expand(
            child: CircularProgressIndicator(
              value: progress,
              strokeWidth: 10,
              strokeCap: StrokeCap.round,
              backgroundColor: scheme.surfaceContainerHighest,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    '$percent%',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'done',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );

    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          store.allDoneToday
              ? 'All done for today'
              : store.isEmpty
                  ? 'Ready when you are'
                  : 'Keep the momentum',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          store.isEmpty
              ? 'Add a habit to start your checklist.'
              : store.allDoneToday
                  ? 'Every habit is checked off. Nice work.'
                  : '${store.doneToday} of ${store.total} habits complete today.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            if (constraints.maxWidth < 260) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  ring,
                  const SizedBox(height: 16),
                  copy,
                ],
              );
            }
            return Row(
              children: <Widget>[
                ring,
                const SizedBox(width: 20),
                Expanded(child: copy),
              ],
            );
          },
        ),
      ),
    );
  }
}

const List<String> _weekdays = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> _months = <String>[
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

String _longDate(DateTime date) {
  return '${_weekdays[date.weekday - 1]}, '
      '${_months[date.month - 1]} ${date.day}';
}
