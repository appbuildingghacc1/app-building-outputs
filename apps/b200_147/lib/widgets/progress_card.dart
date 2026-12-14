import 'package:flutter/material.dart';

import '../state/habit_store.dart';
import '../utils/dates.dart';

class ProgressCard extends StatelessWidget {
  const ProgressCard({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final total = store.totalHabits;
    final done = store.completedToday;
    final remaining = total - done;
    final progress = store.todayProgress;

    final String message;
    if (total == 0) {
      message = 'Add your first habit to get started.';
    } else if (remaining == 0) {
      message = 'All done — perfect day!';
    } else if (remaining == 1) {
      message = 'One habit left for a full day.';
    } else {
      message = '$remaining habits left today.';
    }

    final onCard = scheme.onPrimaryContainer;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[scheme.primaryContainer, scheme.tertiaryContainer],
        ),
      ),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 78,
            height: 78,
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: total == 0 ? 0 : progress,
                    strokeWidth: 8,
                    strokeCap: StrokeCap.round,
                    backgroundColor: scheme.surface.withValues(alpha: 0.55),
                    valueColor: AlwaysStoppedAnimation<Color>(scheme.primary),
                  ),
                ),
                Text(
                  total == 0 ? '—' : '$done/$total',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: onCard,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  prettyDate(store.today),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: onCard.withValues(alpha: 0.75),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  message,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: onCard,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${store.checkInsLastSevenDays} check-ins in the last 7 days',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: onCard.withValues(alpha: 0.75),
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
