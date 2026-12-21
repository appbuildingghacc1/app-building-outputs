import 'package:flutter/material.dart';

import '../data/habit_store.dart';
import '../models/habit.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_tile.dart';

class HabitsPage extends StatelessWidget {
  const HabitsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final HabitStore store = HabitScope.of(context);
    final ThemeData theme = Theme.of(context);
    final List<Habit> habits = store.habits;

    if (habits.isEmpty) {
      return CustomScrollView(
        primary: false,
        slivers: <Widget>[
          const SliverAppBar.large(title: Text('Habits')),
          SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(
              icon: Icons.spa_rounded,
              title: 'Build your routine',
              message: 'Add the habits you want to practice each day.',
              actionLabel: 'Add your first habit',
              onAction: () => showHabitSheet(context),
            ),
          ),
        ],
      );
    }

    return CustomScrollView(
      primary: false,
      slivers: <Widget>[
        const SliverAppBar.large(title: Text('Habits')),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Text(
              habits.length == 1
                  ? '1 habit in your routine'
                  : '${habits.length} habits in your routine',
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverList.separated(
            itemCount: habits.length,
            itemBuilder: (BuildContext context, int index) {
              return HabitManageTile(habit: habits[index]);
            },
            separatorBuilder: (BuildContext context, int index) {
              return const SizedBox(height: 10);
            },
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => showHabitSheet(context),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add habit'),
              ),
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }
}
