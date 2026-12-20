import '../models/budget_transaction.dart';

/// Builds a CSV (`;` separator, CRLF rows, for French-locale spreadsheets).
class CsvExporter {
  CsvExporter._();

  static const header = 'Date;Libellé;Catégorie;Type;Montant';

  static String build(List<BudgetTransaction> items) {
    final rows = [header];
    for (final t in items) {
      final d = t.date;
      final date = '${d.year}-${d.month.toString().padLeft(2, '0')}-'
          '${d.day.toString().padLeft(2, '0')}';
      rows.add([
        date,
        _cell(t.title),
        _cell(t.category.label),
        t.isExpense ? 'Dépense' : 'Revenu',
        t.amount.toStringAsFixed(2),
      ].join(';'));
    }
    return rows.join('\r\n');
  }

  /// Quotes when needed and neutralises spreadsheet formula injection:
  /// cells starting with = + - @ are prefixed with an apostrophe.
  static String _cell(String raw) {
    var v = raw;
    if (v.isNotEmpty && '=+-@\t\r'.contains(v[0])) v = "'$v";
    if (v.contains(';') ||
        v.contains('"') ||
        v.contains('\n') ||
        v.contains('\r')) {
      v = '"${v.replaceAll('"', '""')}"';
    }
    return v;
  }
}
