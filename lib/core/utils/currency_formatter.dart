import 'package:intl/intl.dart';

class CurrencyFormatter {
  CurrencyFormatter._();

  static final _gbpFormat = NumberFormat.currency(
    locale: 'en_GB',
    symbol: '\u00A3',
    decimalDigits: 2,
  );

  static final _gbpCompact = NumberFormat.currency(
    locale: 'en_GB',
    symbol: '\u00A3',
    decimalDigits: 0,
  );

  static String format(double amount) => _gbpFormat.format(amount);

  static String formatCompact(double amount) {
    if (amount >= 1000) {
      return _gbpCompact.format(amount);
    }
    return _gbpFormat.format(amount);
  }

  static String formatPence(double pence) => '${pence.toStringAsFixed(1)}p';

  static String formatPricePerUnit(double pricePerUnit, String unit) {
    return '${_gbpFormat.format(pricePerUnit)}/$unit';
  }

  static String formatSavings(double savings) {
    if (savings <= 0) return '\u00A30.00';
    return 'Save ${_gbpFormat.format(savings)}';
  }

  static String formatPercentSavings(double original, double discounted) {
    if (original <= 0) return '0%';
    final percent = ((original - discounted) / original * 100).round();
    return '$percent% off';
  }
}
