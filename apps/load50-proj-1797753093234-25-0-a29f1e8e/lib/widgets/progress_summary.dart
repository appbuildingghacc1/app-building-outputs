import 'package:flutter/material.dart';

import '../state/habit_store.dart';

class ProgressSummary extends StatelessWidget {
  const ProgressSummary({super.key, required this.store});

  final HabitStore store;

  String get _message {
    if (store.totalHabits == 0) {
      return 'Add your first habit to start a gentle daily rhythm.';
    }
    if (store.doneToday == store.totalHabits) {
      return 'Everything checked off. Enjoy the rest of your day.';
    }
    if (store.doneToday == 0) {
      return 'A fresh start. Pick one habit and begin.';
    }
    final left = store.totalHabits - store.doneToday;
    return '$left to go. Steady beats perfect.';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final percent = (store.todayProgress * 100).round();

    return Card(
      elevation: 0,
      color: scheme.primaryContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'TODAY',
                        style: textTheme.labelMedium?.copyWith(
                          color: scheme.onPrimaryContainer.withValues(
                            alpha: 0.75,
                          ),
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${store.doneToday} of ${store.totalHabits} habits done',
                        style: textTheme.titleLarge?.copyWith(
                          color: scheme.onPrimaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '$percent%',
                  style: textTheme.displaySmall?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: store.todayProgress,
                minHeight: 10,
                backgroundColor:
                    scheme.onPrimaryContainer.withValues(alpha: 0.14),
                color: scheme.primary,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              _message,
              style: textTheme.bodyMedium?.copyWith(
                color: scheme.onPrimaryContainer.withValues(alpha: 0.82),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
