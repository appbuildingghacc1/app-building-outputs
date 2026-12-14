import 'package:flutter/material.dart';

import '../models/expense.dart';
import '../state/expense_tracker.dart';
import '../utils/formatters.dart';

class SummaryCard extends StatelessWidget {
  const SummaryCard({super.key, required this.tracker});

  final ExpenseTracker tracker;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final totals = tracker.totalsByCategory;
    final active = ExpenseCategory.values
        .where((category) => (totals[category] ?? 0) > 0)
        .toList();

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Total spent', style: theme.textTheme.labelMedium),
            const SizedBox(height: 2),
            Text(
              formatCurrency(tracker.total),
              style: theme.textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${tracker.expenses.length} expenses across ${active.length} '
              '${active.length == 1 ? 'category' : 'categories'}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (active.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final category in active)
                    Chip(
                      avatar: Icon(
                        category.icon,
                        size: 16,
                        color: category.color,
                      ),
                      label: Text(
                        '${category.label} '
                        '${formatCurrency(totals[category]!)}',
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
