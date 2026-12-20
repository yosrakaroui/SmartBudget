import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/budget_transaction.dart';
import '../../models/spending_category.dart';
import '../../providers/budget_provider.dart';
import '../../utils/formatters.dart';
import '../../utils/validators.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class TransactionFormPage extends StatefulWidget {
  const TransactionFormPage({super.key, this.initial});

  final BudgetTransaction? initial;

  /// Opens the form. A pushed route sits above the screen that owns the
  /// BudgetProvider, so the provider must be forwarded explicitly.
  static Future<void> open(BuildContext context, {BudgetTransaction? initial}) {
    final provider = context.read<BudgetProvider>();
    return Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => ChangeNotifierProvider<BudgetProvider>.value(
        value: provider,
        child: TransactionFormPage(initial: initial),
      ),
    ));
  }

  @override
  State<TransactionFormPage> createState() => _TransactionFormPageState();
}

class _TransactionFormPageState extends State<TransactionFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _amount;
  late TransactionType _type;
  late SpendingCategory _category;
  late DateTime _date;
  bool _saving = false;
  static const _saveTimeout = Duration(seconds: 8);

  @override
  void initState() {
    super.initState();
    final t = widget.initial;
    _title = TextEditingController(text: t?.title ?? '');
    _amount = TextEditingController(
        text: t == null ? '' : t.amount.toStringAsFixed(2));
    _type = t?.type ?? TransactionType.expense;
    _category = t?.category ?? SpendingCategory.forType(_type).first;
    _date = t?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<BudgetProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _saving = true);
    try {
      final transaction = BudgetTransaction(
        id: widget.initial?.id ?? '',
        title: _title.text.trim(),
        amount: Formatters.parseAmount(_amount.text)!,
        category: _category,
        date: _date,
      );
      await provider.saveTransaction(transaction).timeout(_saveTimeout);
      navigator.pop();
    } on TimeoutException {
      messenger.showSnackBar(const SnackBar(
          content: Text('Pas de réponse de la base de données. '
              'Vérifiez la connexion et les règles Firestore.')));
      if (mounted) setState(() => _saving = false);
    } catch (e) {
      debugPrint('saveTransaction failed: $e');
      messenger.showSnackBar(
          const SnackBar(content: Text("Enregistrement impossible.")));
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.initial != null;
    return Scaffold(
      appBar: AppBar(
          title: Text(editing ? 'Modifier la transaction' : 'Nouvelle transaction')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SegmentedButton<TransactionType>(
                  segments: const [
                    ButtonSegment(
                        value: TransactionType.expense, label: Text('Dépense')),
                    ButtonSegment(
                        value: TransactionType.income, label: Text('Revenu')),
                  ],
                  selected: {_type},
                  onSelectionChanged: (s) => setState(() {
                    _type = s.first;
                    _category = SpendingCategory.forType(_type).first;
                  }),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _title,
                  label: 'Libellé',
                  icon: Icons.edit_outlined,
                  textInputAction: TextInputAction.next,
                  validator: (v) => Validators.requiredField(v, 'Le libellé'),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _amount,
                  label: 'Montant (${Formatters.currency})',
                  icon: Icons.attach_money,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  validator: Validators.amount,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<SpendingCategory>(
                  key: ValueKey(_type),
                  initialValue: _category,
                  decoration: const InputDecoration(
                    labelText: 'Catégorie',
                    prefixIcon: Icon(Icons.category_outlined),
                  ),
                  items: [
                    for (final c in SpendingCategory.forType(_type))
                      DropdownMenuItem(value: c, child: Text(c.label)),
                  ],
                  onChanged: (c) => setState(() => _category = c ?? _category),
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.calendar_today),
                  label: Text(Formatters.date(_date)),
                ),
                const SizedBox(height: 24),
                CustomButton(
                  label: 'Enregistrer',
                  isLoading: _saving,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}