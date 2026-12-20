import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../models/budget_transaction.dart';
import '../../models/spending_category.dart';
import '../../providers/budget_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/csv_export.dart';
import '../../widgets/month_selector.dart';
import '../../widgets/transaction_tile.dart';
import '../transactions/transaction_form_page.dart';

class TransactionsTab extends StatefulWidget {
  const TransactionsTab({super.key});

  @override
  State<TransactionsTab> createState() => _TransactionsTabState();
}

class _TransactionsTabState extends State<TransactionsTab> {
  late final TextEditingController _search;

  @override
  void initState() {
    super.initState();
    _search =
        TextEditingController(text: context.read<BudgetProvider>().filter.query);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _delete(BudgetProvider p, BudgetTransaction t) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await p.deleteTransaction(t.id);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: const Text('Transaction supprimée.'),
          action: SnackBarAction(
            label: 'Annuler',
            onPressed: () => p.saveTransaction(t),
          ),
        ));
    } catch (_) {
      messenger.showSnackBar(
          const SnackBar(content: Text('Suppression impossible.')));
    }
  }

  Future<void> _export(List<BudgetTransaction> items) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: CsvExporter.build(items)));
    messenger.showSnackBar(SnackBar(
        content: Text('${items.length} transaction(s) copiée(s) en CSV.')));
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<BudgetProvider>();
    final items = p.filteredTransactions;
    final filter = p.filter;
    return Column(
      children: [
        const Padding(padding: EdgeInsets.only(top: 16), child: MonthSelector()),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: TextField(
            controller: _search,
            decoration: InputDecoration(
              hintText: 'Rechercher un libellé ou une catégorie',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _search.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Effacer la recherche',
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _search.clear();
                        p.filter = filter.copyWith(query: '');
                      },
                    ),
            ),
            onChanged: (v) => p.filter = filter.copyWith(query: v),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              FilterChip(
                label: const Text('Dépenses'),
                selected: filter.type == TransactionType.expense,
                onSelected: (s) => p.filter = s
                    ? filter.copyWith(
                        type: TransactionType.expense, clearCategory: true)
                    : filter.copyWith(clearType: true),
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: const Text('Revenus'),
                selected: filter.type == TransactionType.income,
                onSelected: (s) => p.filter = s
                    ? filter.copyWith(
                        type: TransactionType.income, clearCategory: true)
                    : filter.copyWith(clearType: true),
              ),
              const SizedBox(width: 8),
              PopupMenuButton<SpendingCategory?>(
                tooltip: 'Filtrer par catégorie',
                onSelected: (c) => p.filter = c == null
                    ? filter.copyWith(clearCategory: true)
                    : filter.copyWith(category: c, clearType: true),
                itemBuilder: (_) => [
                  const PopupMenuItem(value: null, child: Text('Toutes')),
                  for (final c in SpendingCategory.values)
                    PopupMenuItem(value: c, child: Text(c.label)),
                ],
                child: Chip(
                  avatar: const Icon(Icons.category_outlined, size: 18),
                  label: Text(filter.category?.label ?? 'Catégorie'),
                ),
              ),
              const SizedBox(width: 8),
              ActionChip(
                avatar: const Icon(Icons.download_outlined, size: 18),
                label: const Text('Export CSV'),
                onPressed: items.isEmpty ? null : () => _export(items),
              ),
            ],
          ),
        ),
        Expanded(
          child: items.isEmpty
              ? Center(
                  child: Text(filter.isActive
                      ? 'Aucun résultat pour ces filtres.'
                      : 'Aucune transaction ce mois-ci.'))
              : ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (context, i) {
                    final t = items[i];
                    return Dismissible(
                      key: ValueKey(t.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        color: AppTheme.error,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 24),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      onDismissed: (_) => _delete(p, t),
                      child: TransactionTile(
                        transaction: t,
                        onTap: () =>
                            TransactionFormPage.open(context, initial: t),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
