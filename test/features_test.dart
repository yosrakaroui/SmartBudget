import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:smart_budget/models/budget_transaction.dart';
import 'package:smart_budget/models/savings_goal.dart';
import 'package:smart_budget/models/spending_category.dart';
import 'package:smart_budget/models/transaction_filter.dart';
import 'package:smart_budget/providers/auth_provider.dart';
import 'package:smart_budget/providers/budget_provider.dart';
import 'package:smart_budget/screens/home/home_page.dart';
import 'package:smart_budget/services/auth_service.dart';
import 'package:smart_budget/services/in_memory_budget_repository.dart';
import 'package:smart_budget/utils/csv_export.dart';

final _now = DateTime(2026, 11, 15);

BudgetTransaction _tx(String title, double amount, SpendingCategory c,
        {DateTime? date}) =>
    BudgetTransaction(
        id: '', title: title, amount: amount, category: c, date: date ?? _now);

Future<BudgetProvider> _provider(InMemoryBudgetRepository repo) async {
  final p = BudgetProvider(repo, now: _now);
  await Future<void>.delayed(Duration.zero);
  return p;
}

void main() {
  group('TransactionFilter', () {
    test('matches by text, type and category', () async {
      final repo = InMemoryBudgetRepository();
      await repo.saveTransaction(_tx('Courses Carrefour', 30, SpendingCategory.food));
      await repo.saveTransaction(_tx('Bus', 5, SpendingCategory.transport));
      await repo.saveTransaction(_tx('Paie', 900, SpendingCategory.salary));
      final p = await _provider(repo);
      expect(p.filteredTransactions, hasLength(3));

      p.filter = const TransactionFilter(query: 'carref');
      expect(p.filteredTransactions.single.title, 'Courses Carrefour');

      p.filter = const TransactionFilter(query: 'transport'); // category label
      expect(p.filteredTransactions.single.title, 'Bus');

      p.filter = const TransactionFilter(type: TransactionType.income);
      expect(p.filteredTransactions.single.title, 'Paie');

      p.filter = const TransactionFilter(category: SpendingCategory.food);
      expect(p.filteredTransactions.single.title, 'Courses Carrefour');
      expect(p.filter.isActive, isTrue);
      p.dispose();
    });
  });

  group('Statistics', () {
    test('trend, expense change and top categories', () async {
      final repo = InMemoryBudgetRepository();
      await repo.saveTransaction(_tx('a', 100, SpendingCategory.food));
      await repo.saveTransaction(_tx('b', 50, SpendingCategory.transport));
      await repo.saveTransaction(_tx('s', 1000, SpendingCategory.salary));
      await repo.saveTransaction(
          _tx('old', 100, SpendingCategory.food, date: DateTime(2026, 10, 2)));
      await repo.saveTransaction(
          _tx('older', 40, SpendingCategory.food, date: DateTime(2025, 12, 2)));
      final p = await _provider(repo);

      final trend = p.trend();
      expect(trend, hasLength(6));
      expect(trend.last.expenses, 150);
      expect(trend.last.income, 1000);
      expect(trend[trend.length - 2].expenses, 100);
      // Dec 2025 is 11 months back: outside the 6-month window.
      expect(trend.map((t) => t.expenses).reduce((a, b) => a + b), 250);

      expect(p.expenseChange, closeTo(0.5, 1e-9));
      expect(p.topCategories.first.key, SpendingCategory.food);
      expect(p.topCategories.first.value, 100);

      p.previousMonth(); // October: no September expenses to compare with
      expect(p.expenseChange, isNull);
      p.dispose();
    });
  });

  group('CsvExporter', () {
    test('builds rows and neutralises formulas / quotes', () {
      final csv = CsvExporter.build([
        BudgetTransaction(
            id: '1',
            title: '=HYPERLINK("x")',
            amount: 12.5,
            category: SpendingCategory.food,
            date: DateTime(2026, 11, 3)),
        BudgetTransaction(
            id: '2',
            title: 'a;b',
            amount: 100,
            category: SpendingCategory.salary,
            date: DateTime(2026, 11, 4)),
      ]);
      final lines = csv.split('\r\n');
      expect(lines.first, CsvExporter.header);
      expect(lines[1], '2026-11-03;"\'=HYPERLINK(""x"")";Alimentation;Dépense;12.50');
      expect(lines[2], '2026-11-04;"a;b";Salaire;Revenu;100.00');
    });
  });

  group('Savings goals', () {
    test('model progress is clamped and reached flag works', () {
      const g = SavingsGoal(id: 'x', name: 'Voyage', target: 200, saved: 50);
      expect(g.progress, 0.25);
      expect(g.remaining, 150);
      expect(g.copyWith(saved: 250).progress, 1);
      expect(g.copyWith(saved: 250).isReached, isTrue);
      expect(const SavingsGoal(id: '', name: 'z', target: 0).progress, 0);
    });

    test('create, contribute, withdraw (floored at 0), delete', () async {
      final repo = InMemoryBudgetRepository();
      final p = await _provider(repo);
      await p.saveGoal(const SavingsGoal(id: '', name: 'PC', target: 1000));
      await Future<void>.delayed(Duration.zero);
      var g = p.goals.single;
      await p.contribute(g, 300);
      await Future<void>.delayed(Duration.zero);
      g = p.goals.single;
      expect(g.saved, 300);
      await p.contribute(g, -500);
      await Future<void>.delayed(Duration.zero);
      expect(p.goals.single.saved, 0);
      await p.deleteGoal(g.id);
      await Future<void>.delayed(Duration.zero);
      expect(p.goals, isEmpty);
      p.dispose();
    });
  });

  group('UI', () {
    Widget app(BudgetProvider budget) => ChangeNotifierProvider(
          create: (_) => AuthProvider(service: AuthService()),
          child: MaterialApp(
            home: ChangeNotifierProvider<BudgetProvider>.value(
              value: budget,
              child: const HomePage(),
            ),
          ),
        );

    testWidgets('search narrows the list and shows the empty-result message',
        (tester) async {
      final repo = InMemoryBudgetRepository();
      final today = DateTime.now();
      await repo.saveTransaction(_tx('Pizza', 10, SpendingCategory.food, date: today));
      await repo.saveTransaction(_tx('Bus', 2, SpendingCategory.transport, date: today));
      final budget = BudgetProvider(repo);
      await tester.pumpWidget(app(budget));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Transactions').last);
      await tester.pumpAndSettle();
      expect(find.text('Pizza'), findsOneWidget);
      expect(find.text('Bus'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'piz');
      await tester.pumpAndSettle();
      expect(find.text('Pizza'), findsOneWidget);
      expect(find.text('Bus'), findsNothing);

      await tester.enterText(find.byType(TextField), 'zzz');
      await tester.pumpAndSettle();
      expect(find.text('Aucun résultat pour ces filtres.'), findsOneWidget);
    });

    testWidgets('goals tab: empty state, then create a goal', (tester) async {
      final budget = BudgetProvider(InMemoryBudgetRepository());
      await tester.pumpWidget(app(budget));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Objectifs').last);
      await tester.pumpAndSettle();
      expect(find.textContaining('Aucun objectif'), findsOneWidget);

      await tester.tap(find.text('Objectif'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).at(0), 'Voyage');
      await tester.enterText(find.byType(TextFormField).at(1), '500');
      await tester.tap(find.text('Créer'));
      await tester.pumpAndSettle();
      expect(find.text('Voyage'), findsOneWidget);
      expect(budget.goals.single.target, 500);
    });

    testWidgets('dashboard shows breakdown and trend', (tester) async {
      final repo = InMemoryBudgetRepository();
      await repo.saveTransaction(
          _tx('x', 40, SpendingCategory.food, date: DateTime.now()));
      final budget = BudgetProvider(repo);
      await tester.pumpWidget(app(budget));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Tendance sur 6 mois'), 200);
      expect(find.text('Répartition des dépenses'), findsOneWidget);
      expect(find.text('Tendance sur 6 mois'), findsOneWidget);
    });
  });
}
