import '../models/budget_transaction.dart';
import '../models/savings_goal.dart';
import '../models/spending_category.dart';

typedef BudgetRepositoryFactory = BudgetRepository Function(String userId);

/// Storage contract for one user's budget data.
abstract class BudgetRepository {
  Stream<List<BudgetTransaction>> watchTransactions();

  /// Adds when [BudgetTransaction.id] is empty, otherwise replaces (upsert).
  Future<void> saveTransaction(BudgetTransaction transaction);

  Future<void> deleteTransaction(String id);

  /// Monthly limit per category.
  Stream<Map<SpendingCategory, double>> watchBudgets();

  Future<void> setBudget(SpendingCategory category, double limit);

  Future<void> removeBudget(SpendingCategory category);

  Stream<List<SavingsGoal>> watchGoals();

  /// Adds when [SavingsGoal.id] is empty, otherwise replaces (upsert).
  Future<void> saveGoal(SavingsGoal goal);

  Future<void> deleteGoal(String id);
}
