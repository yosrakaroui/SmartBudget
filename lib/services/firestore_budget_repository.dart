import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/budget_transaction.dart';
import '../models/savings_goal.dart';
import '../models/spending_category.dart';
import 'budget_repository.dart';

/// Data lives under users/{uid}/transactions and users/{uid}/budgets.
class FirestoreBudgetRepository implements BudgetRepository {
  FirestoreBudgetRepository(this.userId, {FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final String userId;
  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> get _user =>
      _db.collection('users').doc(userId);
  CollectionReference<Map<String, dynamic>> get _transactions =>
      _user.collection('transactions');
  CollectionReference<Map<String, dynamic>> get _budgets =>
      _user.collection('budgets');
  CollectionReference<Map<String, dynamic>> get _goals =>
      _user.collection('goals');

  @override
  Stream<List<BudgetTransaction>> watchTransactions() {
    return _transactions
        .orderBy('date', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(_fromDoc).toList());
  }

  BudgetTransaction _fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    return BudgetTransaction(
      id: doc.id,
      title: (data['title'] as String?) ?? '',
      amount: ((data['amount'] as num?) ?? 0).toDouble(),
      category: SpendingCategory.fromName(data['category'] as String?),
      date: ((data['date'] as Timestamp?) ?? Timestamp.now()).toDate(),
    );
  }

  @override
  Future<void> saveTransaction(BudgetTransaction t) {
    final data = {
      'title': t.title,
      'amount': t.amount,
      'category': t.category.name,
      'date': Timestamp.fromDate(t.date),
    };
    if (t.id.isEmpty) return _transactions.add(data);
    return _transactions.doc(t.id).set(data);
  }

  @override
  Future<void> deleteTransaction(String id) => _transactions.doc(id).delete();

  @override
  Stream<Map<SpendingCategory, double>> watchBudgets() {
    return _budgets.snapshots().map((snap) {
      final result = <SpendingCategory, double>{};
      for (final doc in snap.docs) {
        final limit = (doc.data()['limit'] as num?)?.toDouble();
        if (limit != null) result[SpendingCategory.fromName(doc.id)] = limit;
      }
      return result;
    });
  }

  @override
  Future<void> setBudget(SpendingCategory category, double limit) =>
      _budgets.doc(category.name).set({'limit': limit});

  @override
  Future<void> removeBudget(SpendingCategory category) =>
      _budgets.doc(category.name).delete();

  @override
  Stream<List<SavingsGoal>> watchGoals() {
    return _goals.snapshots().map((snap) => snap.docs.map((doc) {
          final data = doc.data();
          return SavingsGoal(
            id: doc.id,
            name: (data['name'] as String?) ?? '',
            target: ((data['target'] as num?) ?? 0).toDouble(),
            saved: ((data['saved'] as num?) ?? 0).toDouble(),
          );
        }).toList());
  }

  @override
  Future<void> saveGoal(SavingsGoal g) {
    final data = {'name': g.name, 'target': g.target, 'saved': g.saved};
    if (g.id.isEmpty) return _goals.add(data);
    return _goals.doc(g.id).set(data);
  }

  @override
  Future<void> deleteGoal(String id) => _goals.doc(id).delete();
}