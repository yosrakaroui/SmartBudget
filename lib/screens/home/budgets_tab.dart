import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/spending_category.dart';
import '../../providers/budget_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/formatters.dart';
import '../../utils/validators.dart';
import '../../widgets/month_selector.dart';

class BudgetsTab extends StatelessWidget {
  const BudgetsTab({super.key});

  static Color colorFor(BudgetLevel level) => switch (level) {
        BudgetLevel.ok => AppTheme.primary,
        BudgetLevel.warning => AppTheme.warning,
        BudgetLevel.exceeded => AppTheme.error,
      };

  @override
  Widget build(BuildContext context) {
    final p = context.watch<BudgetProvider>();
    final categories = SpendingCategory.forType(TransactionType.expense);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const MonthSelector(),
        const SizedBox(height: 8),
        for (final c in categories) _BudgetRow(category: c, provider: p),
      ],
    );
  }
}

class _BudgetRow extends StatelessWidget {
  const _BudgetRow({required this.category, required this.provider});

  final SpendingCategory category;
  final BudgetProvider provider;

  Future<void> _edit(BuildContext context) async {
    final current = provider.budgets[category];
    final controller =
        TextEditingController(text: current?.toStringAsFixed(2) ?? '');
    final formKey = GlobalKey<FormState>();
    final messenger = ScaffoldMessenger.of(context);
    final value = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Budget ${category.label}'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Limite mensuelle (${Formatters.currency})',
              helperText: 'Laisser vide pour supprimer',
            ),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? null : Validators.amount(v),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
          FilledButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              Navigator.pop(ctx, Formatters.parseAmount(controller.text) ?? 0);
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (value == null) return;
    try {
      await provider.setBudget(category, value);
    } catch (_) {
      messenger.showSnackBar(
          const SnackBar(content: Text('Enregistrement impossible.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final limit = provider.budgets[category];
    final spent = provider.spent(category);
    final level = provider.levelFor(category);
    final color = BudgetsTab.colorFor(level);
    return Card(
      child: ListTile(
        onTap: () => _edit(context),
        leading: Icon(category.icon),
        title: Text(category.label),
        subtitle: limit == null
            ? Text('Dépensé : ${Formatters.money(spent)} · Aucun budget')
            : Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LinearProgressIndicator(
                      value: (spent / limit).clamp(0.0, 1.0),
                      color: color,
                      minHeight: 6,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${Formatters.money(spent)} / ${Formatters.money(limit)}'
                      '${level == BudgetLevel.exceeded ? ' · Dépassé' : ''}',
                      style: TextStyle(
                          color: level == BudgetLevel.ok ? null : color),
                    ),
                  ],
                ),
              ),
        trailing: const Icon(Icons.edit_outlined),
      ),
    );
  }
}