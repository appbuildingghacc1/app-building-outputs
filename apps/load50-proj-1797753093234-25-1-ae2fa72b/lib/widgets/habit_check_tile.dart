import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import 'habit_visuals.dart';

class HabitCheckTile extends StatelessWidget {
  const HabitCheckTile({
    super.key,
    required this.habit,
    required this.store,
  });

  final Habit habit;
  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = context.habitPalette;
    final done = habit.isDone(store.today);
    final streak = habit.streak(store.today);

    final String subtitle;
    if (done) {
      subtitle = 'Done today';
    } else if (streak == 0) {
      subtitle = 'Not started yet';
    } else if (streak == 1) {
      subtitle = '1 day streak';
    } else {
      subtitle = '$streak day streak';
    }

    return Card(
      clipBehavior: Clip.antiAlias,
      color: done ? palette.successContainer : scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: done
              ? palette.success.withValues(alpha: 0.25)
              : scheme.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
      child: CheckboxListTile(
        value: done,
        onChanged: (_) {
          final nowDone = store.toggleToday(habit.id);
          if (nowDone) {
            HapticFeedback.lightImpact();
          } else {
            HapticFeedback.selectionClick();
          }
        },
        controlAffinity: ListTileControlAffinity.trailing,
        activeColor: palette.success,
        checkColor: palette.onSuccess,
        secondary: HabitAvatar(
          emoji: habit.emoji,
          highlighted: done,
          background: done ? scheme.surface : null,
        ),
        title: Text(
          habit.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: done ? palette.onSuccessContainer : scheme.onSurface,
            decoration: done ? TextDecoration.lineThrough : null,
            decorationColor: palette.onSuccessContainer,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: theme.textTheme.bodySmall?.copyWith(
            color: done
                ? palette.onSuccessContainer.withValues(alpha: 0.85)
                : scheme.onSurfaceVariant,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
}
