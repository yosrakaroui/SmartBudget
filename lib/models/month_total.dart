/// Income and expenses of one calendar month.
class MonthTotal {
  const MonthTotal(this.month, this.income, this.expenses);

  final DateTime month;
  final double income;
  final double expenses;

  double get balance => income - expenses;
}
