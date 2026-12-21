import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../widgets/habit_editor_sheet.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final active = state.activeHabits;
    final paused = state.pausedHabits;

    String countLabel(int count, String singular, String plural) {
      return '$count ${count == 1 ? singular : plural}';
    }

    return CustomScrollView(
      key: const PageStorageKey('habits-scroll'),
      slivers: [
        const SliverAppBar.large(title: Text('Habits')),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          sliver: SliverList.list(
            children: [
              Text(
                'Build a checklist that feels kind, not crowded. Tap a habit to edit it.',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              if (active.isEmpty) ...[
                _HabitsEmptyState(state: state),
                if (paused.isNotEmpty) const SizedBox(height: 24),
              ] else ...[
                _HabitsSectionHeader(
                  title: 'Daily reset',
                  count: countLabel(active.length, 'habit', 'habits'),
                ),
                const SizedBox(height: 12),
                for (final habit in active)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _HabitManageCard(state: state, habit: habit),
                  ),
              ],
              if (paused.isNotEmpty) ...[
                if (active.isNotEmpty) const SizedBox(height: 14),
                _HabitsSectionHeader(
                  title: 'Paused for now',
                  count: countLabel(paused.length, 'paused', 'paused'),
                ),
                const SizedBox(height: 12),
                for (final habit in paused)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _HabitManageCard(state: state, habit: habit),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _HabitsSectionHeader extends StatelessWidget {
  const _HabitsSectionHeader({required this.title, required this.count});

  final String title;
  final String count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            count,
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

class _HabitManageCard extends StatelessWidget {
  const _HabitManageCard({required this.state, required this.habit});

  final AppState state;
  final Habit habit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final active = habit.isActive;
    final iconBackground =
        active ? scheme.secondaryContainer : scheme.surfaceContainerHighest;
    final iconForeground =
        active ? scheme.onSecondaryContainer : scheme.onSurfaceVariant;

    void openEditor() {
      HapticFeedback.selectionClick();
      showHabitEditorSheet(context, state, habit: habit);
    }

    return Semantics(
      button: true,
      label:
          '${habit.title}, ${habit.slot.label}. ${active ? 'Active' : 'Paused'}. Tap to edit.',
      onTap: openEditor,
      child: ExcludeSemantics(
        child: Material(
          color: scheme.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
              color: scheme.outlineVariant.withValues(alpha: 0.55),
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: openEditor,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: iconBackground,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Icon(
                      habit.icon.icon,
                      size: 24,
                      color: iconForeground,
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
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (habit.note.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            habit.note,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  habit.slot.icon,
                                  size: 15,
                                  color: scheme.onSurfaceVariant,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  habit.slot.label,
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            if (!active)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: scheme.surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  'Paused',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Icon(
                      Icons.edit_outlined,
                      size: 21,
                      color: scheme.onSurfaceVariant,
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

class _HabitsEmptyState extends StatelessWidget {
  const _HabitsEmptyState({required this.state});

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
              color: scheme.secondaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.playlist_add_rounded,
              size: 44,
              color: scheme.onSecondaryContainer,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Start with one small thing',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Your daily reset is a blank page. Add a habit that feels doable today.',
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
