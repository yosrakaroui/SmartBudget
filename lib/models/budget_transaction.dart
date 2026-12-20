import 'spending_category.dart';

class BudgetTransaction {
  const BudgetTransaction({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
  });

  final String id;
  final String title;

  /// Always positive; the sign comes from [type].
  final double amount;
  final SpendingCategory category;
  final DateTime date;

  TransactionType get type => category.type;
  bool get isExpense => type == TransactionType.expense;

  BudgetTransaction copyWith({
    String? id,
    String? title,
    double? amount,
    SpendingCategory? category,
    DateTime? date,
  }) =>
      BudgetTransaction(
        id: id ?? this.id,
        title: title ?? this.title,
        amount: amount ?? this.amount,
        category: category ?? this.category,
        date: date ?? this.date,
      );
}