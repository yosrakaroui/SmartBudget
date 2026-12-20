import 'package:flutter/material.dart';

enum TransactionType { income, expense }

/// Fixed category list. The name is the stable key stored in Firestore.
enum SpendingCategory {
  food('Alimentation', Icons.restaurant, TransactionType.expense),
  transport('Transport', Icons.directions_car, TransactionType.expense),
  housing('Logement', Icons.home, TransactionType.expense),
  bills('Factures', Icons.receipt_long, TransactionType.expense),
  health('Santé', Icons.favorite, TransactionType.expense),
  leisure('Loisirs', Icons.sports_esports, TransactionType.expense),
  shopping('Achats', Icons.shopping_bag, TransactionType.expense),
  otherExpense('Autre dépense', Icons.more_horiz, TransactionType.expense),
  salary('Salaire', Icons.payments, TransactionType.income),
  gift('Cadeau', Icons.card_giftcard, TransactionType.income),
  otherIncome('Autre revenu', Icons.add_circle_outline, TransactionType.income);

  const SpendingCategory(this.label, this.icon, this.type);

  final String label;
  final IconData icon;
  final TransactionType type;

  static List<SpendingCategory> forType(TransactionType type) =>
      values.where((c) => c.type == type).toList();

  static SpendingCategory fromName(String? name) => values.firstWhere(
        (c) => c.name == name,
        orElse: () => SpendingCategory.otherExpense,
      );
}