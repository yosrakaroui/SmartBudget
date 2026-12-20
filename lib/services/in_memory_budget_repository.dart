import 'dart:async';

import '../models/budget_transaction.dart';
import '../models/savings_goal.dart';
import '../models/spending_category.dart';
import 'budget_repository.dart';

/// Non-persistent implementation, used by tests.
class InMemoryBudgetRepository implements BudgetRepository {
  final List<BudgetTransaction> _transactions = [];
  final Map<SpendingCategory, double> _budgets = {};
  final _txController = StreamController<List<BudgetTransaction>>.broadcast();
  final _budgetController =
      StreamController<Map<SpendingCategory, double>>.broadcast();
  final List<SavingsGoal> _goals = [];
  final _goalController = StreamController<List<SavingsGoal>>.broadcast();
  int _nextId = 1;

  @override
  Stream<List<BudgetTransaction>> watchTransactions() async* {
    yield List.unmodifiable(_transactions);
    yield* _txController.stream;
  }

  @override
  Future<void> saveTransaction(BudgetTransaction t) async {
    if (t.id.isEmpty) {
      _transactions.add(t.copyWith(id: '${_nextId++}'));
    } else {
      final i = _transactions.indexWhere((e) => e.id == t.id);
      // Upsert, like Firestore `set`: lets a deleted item be restored (undo).
      if (i >= 0) {
        _transactions[i] = t;
      } else {
        _transactions.add(t);
      }
    }
    _txController.add(List.unmodifiable(_transactions));
  }

  @override
  Future<void> deleteTransaction(String id) async {
    _transactions.removeWhere((e) => e.id == id);
    _txController.add(List.unmodifiable(_transactions));
  }

  @override
  Stream<Map<SpendingCategory, double>> watchBudgets() async* {
    yield Map.unmodifiable(_budgets);
    yield* _budgetController.stream;
  }

  @override
  Future<void> setBudget(SpendingCategory category, double limit) async {
    _budgets[category] = limit;
    _budgetController.add(Map.unmodifiable(_budgets));
  }

  @override
  Future<void> removeBudget(SpendingCategory category) async {
    _budgets.remove(category);
    _budgetController.add(Map.unmodifiable(_budgets));
  }

  @override
  Stream<List<SavingsGoal>> watchGoals() async* {
    yield List.unmodifiable(_goals);
    yield* _goalController.stream;
  }

  @override
  Future<void> saveGoal(SavingsGoal g) async {
    if (g.id.isEmpty) {
      _goals.add(g.copyWith(id: 'g${_nextId++}'));
    } else {
      final i = _goals.indexWhere((e) => e.id == g.id);
      if (i >= 0) {
        _goals[i] = g;
      } else {
        _goals.add(g);
      }
    }
    _goalController.add(List.unmodifiable(_goals));
  }

  @override
  Future<void> deleteGoal(String id) async {
    _goals.removeWhere((e) => e.id == id);
    _goalController.add(List.unmodifiable(_goals));
  }
}