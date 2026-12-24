import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../utils/arabic_date.dart';
import '../widgets/common.dart';
import '../widgets/habit_form_sheet.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final habits = store.habits;
    final today = store.today;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'كل العادات',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      floatingActionButton: habits.isEmpty
          ? null
          : FloatingActionButton.extended(
              heroTag: null,
              onPressed: () {
                HapticFeedback.selectionClick();
                showHabitFormSheet(context, store: store);
              },
              icon: const Icon(Icons.add_rounded),
              label: const Text('عادة جديدة'),
            ),
      body: habits.isEmpty
          ? EmptyState(
              icon: Icons.checklist_rounded,
              title: 'قائمتك فارغة',
              message: 'أضف عادة جديدة لتظهر هنا مع سلسلة أيامها وتقدمها الأسبوعي.',
              actionLabel: 'أضف عادتك الأولى',
              onAction: () {
                HapticFeedback.selectionClick();
                showHabitFormSheet(context, store: store);
              },
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    'لديك ${habits.length} عادات نشطة، اضغط على النقاط الثلاث للتعديل أو الحذف.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                for (final habit in habits)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _HabitManageCard(
                      store: store,
                      habit: habit,
                      today: today,
                    ),
                  ),
              ],
            ),
    );
  }
}

enum _HabitAction { edit, delete }

class _HabitManageCard extends StatelessWidget {
  const _HabitManageCard({
    required this.store,
    required this.habit,
    required this.today,
  });

  final HabitStore store;
  final Habit habit;
  final DateTime today;

  Future<void> _confirmDelete(BuildContext context) async {
    final scheme = Theme.of(context).colorScheme;
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('حذف العادة؟'),
          content: Text(
            'سيتم حذف «${habit.name}» وسجل إنجازاتها نهائيًا.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: scheme.error,
                foregroundColor: scheme.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('حذف'),
            ),
          ],
        );
      },
    );
    if (confirmed == true) {
      HapticFeedback.mediumImpact();
      store.removeHabit(habit);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('تم حذف «${habit.name}»')),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accent = HabitPalette.of(habit.colorIndex, scheme.brightness);
    final streak = habit.streak(today);
    final weekly = habit.completionsLast7(today);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.16),
                    shape: BoxShape.circle,
                  ),
                  child: Text(habit.emoji, style: const TextStyle(fontSize: 23)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        habit.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            streak > 0
                                ? Icons.local_fire_department_rounded
                                : Icons.flag_outlined,
                            size: 17,
                            color: streak > 0 ? accent : scheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              streak > 0
                                  ? 'سلسلة نجاح: ${streakLabel(streak)}'
                                  : 'لا سلسلة بعد',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<_HabitAction>(
                  tooltip: 'خيارات العادة',
                  icon: Icon(Icons.more_vert_rounded, color: scheme.onSurfaceVariant),
                  onSelected: (action) {
                    switch (action) {
                      case _HabitAction.edit:
                        HapticFeedback.selectionClick();
                        showHabitFormSheet(context, store: store, habit: habit);
                      case _HabitAction.delete:
                        _confirmDelete(context);
                    }
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(
                      value: _HabitAction.edit,
                      child: Row(
                        children: [
                          Icon(Icons.edit_outlined, size: 20),
                          SizedBox(width: 10),
                          Text('تعديل'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: _HabitAction.delete,
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline_rounded, size: 20),
                          SizedBox(width: 10),
                          Text('حذف'),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                WeekDots(habit: habit, today: today),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '$weekly من 7 أيام',
                    textAlign: TextAlign.end,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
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
