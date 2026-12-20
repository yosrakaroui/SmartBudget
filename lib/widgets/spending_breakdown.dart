import 'package:flutter/material.dart';

import '../providers/budget_provider.dart';
import '../utils/app_theme.dart';
import '../utils/formatters.dart';

/// Expense share per category for the selected month, plus the change
/// versus the previous month. Values are always shown as text too.
class SpendingBreakdown extends StatelessWidget {
  const SpendingBreakdown({super.key, required this.provider});

  final BudgetProvider provider;

  @override
  Widget build(BuildContext context) {
    final entries = provider.topCategories;
    if (entries.isEmpty) return const SizedBox.shrink();
    final total = provider.expenses;
    final change = provider.expenseChange;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Répartition des dépenses',
                style: Theme.of(context).textTheme.titleMedium),
            if (change != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '${change >= 0 ? '+' : '−'}${(change.abs() * 100).round()} % '
                  'par rapport au mois précédent',
                  key: const Key('expense-change'),
                  style: TextStyle(
                      color: change > 0 ? AppTheme.error : AppTheme.primary),
                ),
              ),
            const SizedBox(height: 12),
            for (final e in entries)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(e.key.icon, size: 16),
                        const SizedBox(width: 8),
                        Expanded(child: Text(e.key.label)),
                        Text('${(e.value / total * 100).round()} % · '
                            '${Formatters.money(e.value)}'),
                      ],
                    ),
                    const SizedBox(height: 4),
                    LinearProgressIndicator(
                      value: (e.value / total).clamp(0.0, 1.0),
                      minHeight: 6,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
