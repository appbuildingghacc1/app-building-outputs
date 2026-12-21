import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../widgets/habit_editor_sheet.dart';
import 'habits_screen.dart';
import 'journey_screen.dart';
import 'today_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late final AppState _state;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _state = AppState();
  }

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  void _selectDestination(int index) {
    if (index == _selectedIndex) return;
    HapticFeedback.selectionClick();
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      state: _state,
      child: Builder(
        builder: (context) {
          final state = AppStateScope.of(context);
          final showTodayFooter = _selectedIndex == 0 &&
              (state.activeHabits.isNotEmpty || state.todayFinished);
          final showHabitsFooter =
              _selectedIndex == 2 && state.activeHabits.isNotEmpty;

          return Scaffold(
            body: IndexedStack(
              index: _selectedIndex,
              children: const [
                TodayScreen(),
                JourneyScreen(),
                HabitsScreen(),
              ],
            ),
            bottomNavigationBar: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (showTodayFooter) _TodayFooter(state: state),
                if (showHabitsFooter) _HabitsFooter(state: state),
                NavigationBar(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: _selectDestination,
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.check_circle_outline_rounded),
                      selectedIcon: Icon(Icons.check_circle_rounded),
                      label: 'Today',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.explore_outlined),
                      selectedIcon: Icon(Icons.explore_rounded),
                      label: 'Journey',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.checklist_outlined),
                      selectedIcon: Icon(Icons.checklist_rounded),
                      label: 'Habits',
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _BottomActionSurface extends StatelessWidget {
  const _BottomActionSurface({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(
          top: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: 0.45),
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: child,
      ),
    );
  }
}

class _TodayFooter extends StatelessWidget {
  const _TodayFooter({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return _BottomActionSurface(
      child: state.todayFinished
          ? _SavedCheckInBar(state: state)
          : SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: state.activeHabits.isEmpty
                    ? null
                    : () {
                        HapticFeedback.mediumImpact();
                        state.finishToday();
                      },
                icon: const Icon(Icons.check_rounded),
                label: const Text('Finish check-in'),
              ),
            ),
    );
  }
}

class _SavedCheckInBar extends StatelessWidget {
  const _SavedCheckInBar({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: scheme.primaryContainer,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.check_rounded,
            color: scheme.onPrimaryContainer,
            size: 22,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Check-in saved',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Come back tomorrow',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        OutlinedButton(
          onPressed: () {
            HapticFeedback.selectionClick();
            state.reopenToday();
          },
          child: const Text('Edit'),
        ),
      ],
    );
  }
}

class _HabitsFooter extends StatelessWidget {
  const _HabitsFooter({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return _BottomActionSurface(
      child: SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: () {
            HapticFeedback.lightImpact();
            showHabitEditorSheet(context, state);
          },
          icon: const Icon(Icons.add_rounded),
          label: const Text('Add habit'),
        ),
      ),
    );
  }
}
