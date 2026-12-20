class Formatters {
  Formatters._();

  static const String currency = 'DT';

  static String money(double value) {
    final fixed = value.abs().toStringAsFixed(2);
    final parts = fixed.split('.');
    final intPart = parts[0].replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '\u202F');
    final sign = value < 0 ? '-' : '';
    return '$sign$intPart,${parts[1]} $currency';
  }

  static String date(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  static const _months = [
    'Janvier', 'Février', 'Mars', 'Avril', 'Mai', 'Juin', 'Juillet',
    'Août', 'Septembre', 'Octobre', 'Novembre', 'Décembre'
  ];

  static String month(DateTime d) => '${_months[d.month - 1]} ${d.year}';

  /// Parses a user-entered amount; accepts a comma as decimal separator.
  static double? parseAmount(String? raw) {
    if (raw == null) return null;
    return double.tryParse(raw.trim().replaceAll(',', '.'));
  }
}