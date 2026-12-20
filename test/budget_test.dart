import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:smart_budget/models/budget_transaction.dart';
import 'package:smart_budget/models/spending_category.dart';
import 'package:smart_budget/providers/auth_provider.dart';
import 'package:smart_budget/providers/budget_provider.dart';
import 'package:smart_budget/screens/home/home_page.dart';
import 'package:smart_budget/services/auth_service.dart';
import 'package:smart_budget/services/in_memory_budget_repository.dart';
import 'package:smart_budget/utils/formatters.dart';
import 'package:smart_budget/utils/validators.dart';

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
  group('Formatters', () {
    test('money groups thousands and uses comma', () {
      expect(Formatters.money(1234.5), '1\u202F234,50 DT');
      expect(Formatters.money(-10), '-10,00 DT');
    });
    test('parseAmount accepts comma', () {
      expect(Formatters.parseAmount('12,5'), 12.5);
      expect(Formatters.parseAmount('abc'), isNull);
    });
  });

  group('Validators.amount', () {
    test('rejects invalid, zero and negative', () {
      expect(Validators.amount('x'), isNotNull);
      expect(Validators.amount('0'), isNotNull);
      expect(Validators.amount('-5'), isNotNull);
      expect(Validators.amount('5,25'), isNull);
    });
  });

  group('BudgetProvider', () {
    test('computes income, expenses, balance for the selected month', () async {
      final repo = InMemoryBudgetRepository();
      await repo.saveTransaction(_tx('Paie', 2000, SpendingCategory.salary));
      await repo.saveTransaction(_tx('Courses', 300, SpendingCategory.food));
      await repo.saveTransaction(_tx('Bus', 50, SpendingCategory.transport));
      await repo.saveTransaction(
          _tx('Old', 999, SpendingCategory.food, date: DateTime(2026, 10, 3)));
      final p = await _provider(repo);
      expect(p.income, 2000);
      expect(p.expenses, 350);
      expect(p.balance, 1650);
      p.previousMonth();
      expect(p.expenses, 999);
      p.nextMonth();
      p.nextMonth();
      expect(p.monthTransactions, isEmpty);
      p.dispose();
    });

    test('budget levels: ok, warning at 80%, exceeded above 100%', () async {
      final repo = InMemoryBudgetRepository();
      await repo.setBudget(SpendingCategory.food, 100);
      final p = await _provider(repo);
      expect(p.levelFor(SpendingCategory.food), BudgetLevel.ok);
      await repo.saveTransaction(_tx('a', 80, SpendingCategory.food));
      await Future<void>.delayed(Duration.zero);
      expect(p.levelFor(SpendingCategory.food), BudgetLevel.warning);
      expect(p.alerts, [SpendingCategory.food]);
      await repo.saveTransaction(_tx('b', 21, SpendingCategory.food));
      await Future<void>.delayed(Duration.zero);
      expect(p.levelFor(SpendingCategory.food), BudgetLevel.exceeded);
      expect(p.levelFor(SpendingCategory.transport), BudgetLevel.ok);
      p.dispose();
    });

    test('exactly 100% is warning, not exceeded', () async {
      final repo = InMemoryBudgetRepository();
      await repo.setBudget(SpendingCategory.food, 100);
      await repo.saveTransaction(_tx('a', 100, SpendingCategory.food));
      final p = await _provider(repo);
      expect(p.levelFor(SpendingCategory.food), BudgetLevel.warning);
      p.dispose();
    });

    test('setBudget with 0 removes the budget; delete and edit work', () async {
      final repo = InMemoryBudgetRepository();
      final p = await _provider(repo);
      await p.setBudget(SpendingCategory.food, 50);
      await Future<void>.delayed(Duration.zero);
      expect(p.budgets[SpendingCategory.food], 50);
      await p.setBudget(SpendingCategory.food, 0);
      await Future<void>.delayed(Duration.zero);
      expect(p.budgets, isEmpty);

      await p.saveTransaction(_tx('x', 10, SpendingCategory.food));
      await Future<void>.delayed(Duration.zero);
      final saved = p.monthTransactions.single;
      await p.saveTransaction(saved.copyWith(amount: 25));
      await Future<void>.delayed(Duration.zero);
      expect(p.expenses, 25);
      await p.deleteTransaction(saved.id);
      await Future<void>.delayed(Duration.zero);
      expect(p.monthTransactions, isEmpty);
      p.dispose();
    });
  });

  group('HomePage', () {
    // BudgetProvider lives inside `home`, exactly like AuthGate does, so a
    // pushed route does NOT inherit it unless it is forwarded explicitly.
    Widget app(BudgetProvider budget) => ChangeNotifierProvider(
          create: (_) => AuthProvider(service: AuthService()),
          child: MaterialApp(
            home: ChangeNotifierProvider<BudgetProvider>.value(
              value: budget,
              child: const HomePage(),
            ),
          ),
        );

    testWidgets('adds an expense through the form and updates balance',
        (tester) async {
      final repo = InMemoryBudgetRepository();
      final budget = BudgetProvider(repo, now: DateTime.now());
      await tester.pumpWidget(app(budget));
      await tester.pumpAndSettle();
      expect(find.text('0,00 DT'), findsWidgets);

      await tester.tap(find.text('Ajouter'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText).at(0), 'Courses');
      await tester.enterText(find.byType(EditableText).at(1), '12,50');
      await tester.tap(find.text('Enregistrer'));
      await tester.pumpAndSettle();

      expect(budget.expenses, 12.5);
      expect(find.text('Courses'), findsOneWidget);
      expect(find.text('-12,50 DT'), findsWidgets);
    });

    testWidgets('form rejects an empty submit', (tester) async {
      final budget = BudgetProvider(InMemoryBudgetRepository());
      await tester.pumpWidget(app(budget));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ajouter'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Enregistrer'));
      await tester.pumpAndSettle();
      expect(find.text('Le libellé est requis.'), findsOneWidget);
      expect(find.text('Montant invalide.'), findsOneWidget);
    });

    testWidgets('budget tab shows exceeded state', (tester) async {
      final repo = InMemoryBudgetRepository();
      await repo.setBudget(SpendingCategory.food, 10);
      await repo.saveTransaction(
          _tx('Big', 50, SpendingCategory.food, date: DateTime.now()));
      final budget = BudgetProvider(repo);
      await tester.pumpWidget(app(budget));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Budgets').last);
      await tester.pumpAndSettle();
      expect(find.textContaining('Dépassé'), findsOneWidget);
    });
  });
}