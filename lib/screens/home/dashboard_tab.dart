import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/budget_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/month_selector.dart';
import '../../widgets/spending_breakdown.dart';
import '../../widgets/trend_chart.dart';
import '../../widgets/transaction_tile.dart';

class DashboardTab extends StatelessWidget {
  const DashboardTab({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<BudgetProvider>();
    final recent = p.monthTransactions.take(5).toList();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const MonthSelector(),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Text('Solde du mois',
                    style: Theme.of(context).textTheme.labelLarge),
                const SizedBox(height: 4),
                Text(
                  Formatters.money(p.balance),
                  key: const Key('balance'),
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: p.balance < 0
                            ? Theme.of(context).colorScheme.error
                            : Theme.of(context).colorScheme.onSurface,
                      ),
                ),
              ],
            ),
          ),
        ),
        Row(
          children: [
            Expanded(
                child: _Stat(
                    label: 'Revenus',
                    value: p.income,
                    color: AppTheme.primary,
                    icon: Icons.arrow_downward)),
            Expanded(
                child: _Stat(
                    label: 'Dépenses',
                    value: p.expenses,
                    color: AppTheme.error,
                    icon: Icons.arrow_upward)),
          ],
        ),
        if (p.alerts.isNotEmpty) ...[
          const SizedBox(height: 8),
          Card(
            color: AppTheme.warning.withValues(alpha: 0.12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber, color: AppTheme.warning),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Budgets à surveiller : '
                      '${p.alerts.map((c) => c.label).join(', ')}',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 16),
        Text('Dernières transactions',
            style: Theme.of(context).textTheme.titleMedium),
        if (!p.isLoaded)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (recent.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: Text('Aucune transaction ce mois-ci.')),
          )
        else
          ...recent.map((t) => TransactionTile(transaction: t)),
        const SizedBox(height: 8),
        SpendingBreakdown(provider: p),
        TrendChart(totals: p.trend()),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(
      {required this.label,
      required this.value,
      required this.color,
      required this.icon});

  final String label;
  final double value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 4),
              Text(label),
            ]),
            const SizedBox(height: 4),
            Text(Formatters.money(value),
                style: TextStyle(color: color, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}