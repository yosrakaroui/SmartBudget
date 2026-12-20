import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/savings_goal.dart';
import '../../providers/budget_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/formatters.dart';
import '../../utils/validators.dart';

/// Savings goals: create, contribute, withdraw, delete.
class GoalsTab extends StatelessWidget {
  const GoalsTab({super.key});

  /// Opens the "new goal" dialog. Called from the shell's floating button.
  static Future<void> addGoal(BuildContext context) async {
    final provider = context.read<BudgetProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final goal = await showDialog<SavingsGoal>(
      context: context,
      builder: (_) => const _GoalDialog(),
    );
    if (goal == null) return;
    try {
      await provider.saveGoal(goal);
    } catch (_) {
      messenger.showSnackBar(
          const SnackBar(content: Text('Enregistrement impossible.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<BudgetProvider>();
    final goals = p.goals;
    if (goals.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            "Aucun objectif d'épargne. Créez-en un avec le bouton Objectif.",
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [for (final g in goals) _GoalCard(goal: g)],
    );
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({required this.goal});

  final SavingsGoal goal;

  Future<void> _contribute(BuildContext context, {required bool add}) async {
    final provider = context.read<BudgetProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final amount = await showDialog<double>(
      context: context,
      builder: (_) => _AmountDialog(
          title: add ? 'Ajouter à « ${goal.name} »' : 'Retirer de « ${goal.name} »'),
    );
    if (amount == null) return;
    try {
      await provider.contribute(goal, add ? amount : -amount);
    } catch (_) {
      messenger.showSnackBar(
          const SnackBar(content: Text('Enregistrement impossible.')));
    }
  }

  Future<void> _delete(BuildContext context) async {
    final provider = context.read<BudgetProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Supprimer « ${goal.name} » ?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Annuler')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Supprimer')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await provider.deleteGoal(goal.id);
    } catch (_) {
      messenger.showSnackBar(
          const SnackBar(content: Text('Suppression impossible.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = goal.isReached
        ? AppTheme.primary
        : Theme.of(context).colorScheme.onSurface;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(goal.name,
                      style: Theme.of(context).textTheme.titleMedium),
                ),
                if (goal.isReached)
                  const Icon(Icons.check_circle, color: AppTheme.primary),
                IconButton(
                  tooltip: 'Supprimer',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _delete(context),
                ),
              ],
            ),
            LinearProgressIndicator(
              value: goal.progress,
              minHeight: 8,
              color: color,
            ),
            const SizedBox(height: 6),
            Text('${Formatters.money(goal.saved)} / '
                '${Formatters.money(goal.target)} · '
                '${(goal.progress * 100).floor()} %'
                '${goal.isReached ? ' · Atteint' : ' · Reste ${Formatters.money(goal.remaining)}'}'),
            Row(
              children: [
                TextButton.icon(
                  onPressed: () => _contribute(context, add: true),
                  icon: const Icon(Icons.add),
                  label: const Text('Ajouter'),
                ),
                TextButton.icon(
                  onPressed: goal.saved > 0
                      ? () => _contribute(context, add: false)
                      : null,
                  icon: const Icon(Icons.remove),
                  label: const Text('Retirer'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Dialogs own their controllers so they are disposed with the route,
/// after the closing animation (disposing right after showDialog crashes).
class _GoalDialog extends StatefulWidget {
  const _GoalDialog();

  @override
  State<_GoalDialog> createState() => _GoalDialogState();
}

class _GoalDialogState extends State<_GoalDialog> {
  final _name = TextEditingController();
  final _target = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _name.dispose();
    _target.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nouvel objectif'),
      content: Form(
        key: _formKey,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextFormField(
            controller: _name,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Nom'),
            validator: (v) => Validators.requiredField(v, 'Le nom'),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _target,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
                labelText: 'Montant cible (${Formatters.currency})'),
            validator: Validators.amount,
          ),
        ]),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler')),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.pop(
                context,
                SavingsGoal(
                  id: '',
                  name: _name.text.trim(),
                  target: Formatters.parseAmount(_target.text)!,
                ));
          },
          child: const Text('Créer'),
        ),
      ],
    );
  }
}

class _AmountDialog extends StatefulWidget {
  const _AmountDialog({required this.title});

  final String title;

  @override
  State<_AmountDialog> createState() => _AmountDialogState();
}

class _AmountDialogState extends State<_AmountDialog> {
  final _controller = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration:
              InputDecoration(labelText: 'Montant (${Formatters.currency})'),
          validator: Validators.amount,
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler')),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.pop(context, Formatters.parseAmount(_controller.text));
          },
          child: const Text('Valider'),
        ),
      ],
    );
  }
}
