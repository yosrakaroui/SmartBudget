import 'package:flutter/material.dart';

import '../models/budget_transaction.dart';
import '../utils/app_theme.dart';
import '../utils/formatters.dart';

class TransactionTile extends StatelessWidget {
  const TransactionTile({super.key, required this.transaction, this.onTap});

  final BudgetTransaction transaction;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = transaction;
    final color = t.isExpense ? AppTheme.error : AppTheme.primary;
    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: color.withValues(alpha: 0.12),
        child: Icon(t.category.icon, color: color),
      ),
      title: Text(t.title),
      subtitle: Text('${t.category.label} · ${Formatters.date(t.date)}'),
      trailing: Text(
        '${t.isExpense ? '-' : '+'}${Formatters.money(t.amount)}',
        style: TextStyle(color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}