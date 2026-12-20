import 'package:flutter/material.dart';

import '../models/month_total.dart';
import '../utils/app_theme.dart';
import '../utils/formatters.dart';

/// Income vs expenses bars over the last months. Dependency-free; every bar
/// carries a semantic label so the chart is readable by screen readers.
class TrendChart extends StatelessWidget {
  const TrendChart({super.key, required this.totals});

  final List<MonthTotal> totals;

  static const _short = [
    'Janv', 'Févr', 'Mars', 'Avr', 'Mai', 'Juin', 'Juil', 'Août', 'Sept',
    'Oct', 'Nov', 'Déc'
  ];

  @override
  Widget build(BuildContext context) {
    final maxValue = totals.fold<double>(
        0, (m, t) => [m, t.income, t.expenses].reduce((a, b) => a > b ? a : b));
    const chartHeight = 100.0;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tendance sur ${totals.length} mois',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final t in totals)
                  Expanded(
                    child: Semantics(
                      label: '${Formatters.month(t.month)} : revenus '
                          '${Formatters.money(t.income)}, dépenses '
                          '${Formatters.money(t.expenses)}',
                      child: ExcludeSemantics(
                        child: Column(
                          children: [
                            SizedBox(
                              height: chartHeight,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  _bar(t.income, maxValue, chartHeight,
                                      AppTheme.primary),
                                  const SizedBox(width: 2),
                                  _bar(t.expenses, maxValue, chartHeight,
                                      AppTheme.error),
                                ],
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(_short[t.month.month - 1],
                                style: Theme.of(context).textTheme.labelSmall),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            const Row(children: [
              _Legend(color: AppTheme.primary, label: 'Revenus'),
              SizedBox(width: 16),
              _Legend(color: AppTheme.error, label: 'Dépenses'),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _bar(double value, double max, double height, Color color) {
    final h = max <= 0 ? 0.0 : (value / max * height);
    return Container(
      width: 10,
      height: value > 0 && h < 2 ? 2 : h,
      decoration: BoxDecoration(
        color: color,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(2)),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(children: [
        Container(width: 10, height: 10, color: color),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ]);
}
