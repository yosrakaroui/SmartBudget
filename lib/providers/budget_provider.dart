import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/budget_transaction.dart';
import '../models/month_total.dart';
import '../models/savings_goal.dart';
import '../models/transaction_filter.dart';
import '../models/spending_category.dart';
import '../services/budget_repository.dart';

enum BudgetLevel { ok, warning, exceeded }

class BudgetProvider extends ChangeNotifier {
  BudgetProvider(this._repository, {DateTime? now})
      : _month = _firstOfMonth(now ?? DateTime.now()) {
    _txSub = _repository.watchTransactions().listen((list) {
      _all = list;
      _loaded = true;
      notifyListeners();
    }, onError: _onError);
    _budgetSub = _repository.watchBudgets().listen((map) {
      _budgets = map;
      notifyListeners();
    }, onError: _onError);
    _goalSub = _repository.watchGoals().listen((list) {
      _goals = list;
      notifyListeners();
    }, onError: _onError);
  }

  /// Share of a limit from which a budget is flagged as a warning.
  static const double warningThreshold = 0.8;

  final BudgetRepository _repository;
  late final StreamSubscription<List<BudgetTransaction>> _txSub;
  late final StreamSubscription<Map<SpendingCategory, double>> _budgetSub;

  late final StreamSubscription<List<SavingsGoal>> _goalSub;

  List<SavingsGoal> _goals = const [];
  TransactionFilter _filter = const TransactionFilter();
  List<BudgetTransaction> _all = const [];
  Map<SpendingCategory, double> _budgets = const {};
  DateTime _month;
  bool _loaded = false;
  String? _error;

  static DateTime _firstOfMonth(DateTime d) => DateTime(d.year, d.month);

  bool get isLoaded => _loaded;
  String? get error => _error;
  DateTime get month => _month;
  Map<SpendingCategory, double> get budgets => _budgets;
  List<SavingsGoal> get goals => _goals;
  TransactionFilter get filter => _filter;

  set filter(TransactionFilter value) {
    _filter = value;
    notifyListeners();
  }

  /// Month transactions narrowed by the current [filter].
  List<BudgetTransaction> get filteredTransactions =>
      monthTransactions.where(_filter.matches).toList();

  /// Totals for the [months] months ending at the selected month, oldest first.
  List<MonthTotal> trend({int months = 6}) => [
        for (var i = months - 1; i >= 0; i--)
          _totalFor(DateTime(_month.year, _month.month - i)),
      ];

  MonthTotal _totalFor(DateTime m) {
    var income = 0.0, expenses = 0.0;
    for (final t in _all) {
      if (t.date.year != m.year || t.date.month != m.month) continue;
      if (t.isExpense) {
        expenses += t.amount;
      } else {
        income += t.amount;
      }
    }
    return MonthTotal(m, income, expenses);
  }

  /// Relative change of this month's expenses versus the previous month's;
  /// null when the previous month has none (no meaningful comparison).
  double? get expenseChange {
    final prev = _totalFor(DateTime(_month.year, _month.month - 1)).expenses;
    if (prev <= 0) return null;
    return (expenses - prev) / prev;
  }

  /// Expense categories of the month, largest first.
  List<MapEntry<SpendingCategory, double>> get topCategories =>
      spentByCategory.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));

  List<BudgetTransaction> get monthTransactions => _all
      .where((t) => t.date.year == _month.year && t.date.month == _month.month)
      .toList()
    ..sort((a, b) => b.date.compareTo(a.date));

  double get income => monthTransactions
      .where((t) => !t.isExpense)
      .fold(0.0, (s, t) => s + t.amount);

  double get expenses => monthTransactions
      .where((t) => t.isExpense)
      .fold(0.0, (s, t) => s + t.amount);

  double get balance => income - expenses;

  Map<SpendingCategory, double> get spentByCategory {
    final map = <SpendingCategory, double>{};
    for (final t in monthTransactions.where((t) => t.isExpense)) {
      map[t.category] = (map[t.category] ?? 0) + t.amount;
    }
    return map;
  }

  double spent(SpendingCategory c) => spentByCategory[c] ?? 0;

  BudgetLevel levelFor(SpendingCategory c) {
    final limit = _budgets[c];
    if (limit == null || limit <= 0) return BudgetLevel.ok;
    final ratio = spent(c) / limit;
    if (ratio > 1) return BudgetLevel.exceeded;
    if (ratio >= warningThreshold) return BudgetLevel.warning;
    return BudgetLevel.ok;
  }

  List<SpendingCategory> get alerts => _budgets.keys
      .where((c) => levelFor(c) != BudgetLevel.ok)
      .toList();

  void previousMonth() {
    _month = DateTime(_month.year, _month.month - 1);
    notifyListeners();
  }

  void nextMonth() {
    _month = DateTime(_month.year, _month.month + 1);
    notifyListeners();
  }

  Future<void> saveTransaction(BudgetTransaction t) =>
      _repository.saveTransaction(t);

  Future<void> deleteTransaction(String id) =>
      _repository.deleteTransaction(id);

  Future<void> setBudget(SpendingCategory c, double limit) =>
      limit > 0 ? _repository.setBudget(c, limit) : _repository.removeBudget(c);

  Future<void> saveGoal(SavingsGoal g) => _repository.saveGoal(g);

  Future<void> deleteGoal(String id) => _repository.deleteGoal(id);

  /// Adds [amount] to a goal's saved total (never below zero).
  Future<void> contribute(SavingsGoal g, double amount) =>
      _repository.saveGoal(
          g.copyWith(saved: (g.saved + amount).clamp(0.0, double.infinity)));

  void _onError(Object e) {
    _error = 'Impossible de charger les données.';
    notifyListeners();
  }

  @override
  void dispose() {
    _txSub.cancel();
    _budgetSub.cancel();
    _goalSub.cancel();
    super.dispose();
  }
}