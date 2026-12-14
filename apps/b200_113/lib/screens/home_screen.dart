import 'package:flutter/material.dart';

import '../models/expense.dart';
import '../state/expense_tracker.dart';
import '../widgets/add_expense_sheet.dart';
import '../widgets/expense_tile.dart';
import '../widgets/summary_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.tracker});

  final ExpenseTracker tracker;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: tracker,
      builder: (context, _) {
        final expenses = tracker.visibleExpenses;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Expenses'),
            centerTitle: false,
          ),
          body: Column(
            children: [
              SummaryCard(tracker: tracker),
              _FilterBar(tracker: tracker),
              Expanded(
                child: expenses.isEmpty
                    ? _EmptyState(tracker: tracker)
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(8, 4, 8, 96),
                        itemCount: expenses.length,
                        separatorBuilder: (_, __) =>
                            const Divider(height: 1, indent: 72),
                        itemBuilder: (context, index) => ExpenseTile(
                          expense: expenses[index],
                          tracker: tracker,
                        ),
                      ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => AddExpenseSheet.show(context, tracker),
            icon: const Icon(Icons.add),
            label: const Text('Add expense'),
          ),
        );
      },
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({required this.tracker});

  final ExpenseTracker tracker;

  @override
  Widget build(BuildContext context) {
    final options = <ExpenseCategory?>[null, ...ExpenseCategory.values];
    return SizedBox(
      height: 56,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: options.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = options[index];
          return ChoiceChip(
            label: Text(category?.label ?? 'All'),
            avatar: category == null
                ? null
                : Icon(category.icon, size: 16, color: category.color),
            selected: tracker.filter == category,
            onSelected: (_) => tracker.setFilter(category),
          );
        },
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.tracker});

  final ExpenseTracker tracker;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filter = tracker.filter;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 64,
              color: theme.colorScheme.outline,
            ),
            const SizedBox(height: 12),
            Text(
              filter == null
                  ? 'No expenses yet'
                  : 'No ${filter.label.toLowerCase()} expenses',
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              'Tap "Add expense" to record your first one.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
