import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/budget_provider.dart';
import '../utils/formatters.dart';

class MonthSelector extends StatelessWidget {
  const MonthSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<BudgetProvider>();
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          tooltip: 'Mois précédent',
          icon: const Icon(Icons.chevron_left),
          onPressed: p.previousMonth,
        ),
        Text(Formatters.month(p.month),
            style: Theme.of(context).textTheme.titleMedium),
        IconButton(
          tooltip: 'Mois suivant',
          icon: const Icon(Icons.chevron_right),
          onPressed: p.nextMonth,
        ),
      ],
    );
  }
}