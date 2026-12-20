import 'budget_transaction.dart';
import 'spending_category.dart';

/// Search criteria applied to the transaction list. All fields are optional.
class TransactionFilter {
  const TransactionFilter({this.query = '', this.type, this.category});

  final String query;
  final TransactionType? type;
  final SpendingCategory? category;

  bool get isActive =>
      query.trim().isNotEmpty || type != null || category != null;

  bool matches(BudgetTransaction t) {
    if (type != null && t.type != type) return false;
    if (category != null && t.category != category) return false;
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return t.title.toLowerCase().contains(q) ||
        t.category.label.toLowerCase().contains(q);
  }

  TransactionFilter copyWith({
    String? query,
    TransactionType? type,
    SpendingCategory? category,
    bool clearType = false,
    bool clearCategory = false,
  }) =>
      TransactionFilter(
        query: query ?? this.query,
        type: clearType ? null : (type ?? this.type),
        category: clearCategory ? null : (category ?? this.category),
      );
}
