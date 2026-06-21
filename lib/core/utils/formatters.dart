import 'package:intl/intl.dart';

/// Utility helpers for formatting data values.
class Formatters {
  Formatters._();

  static final NumberFormat _currencyFormatter = NumberFormat.currency(
    symbol: '\$',
    decimalDigits: 2,
  );

  /// Formats a double as a USD currency string e.g. "$29.99".
  static String currency(double amount) => _currencyFormatter.format(amount);

  /// Formats a rating double to one decimal place e.g. "4.3".
  static String rating(double rating) => rating.toStringAsFixed(1);

  /// Formats a large integer with commas e.g. "1,234".
  static String count(int count) =>
      NumberFormat.decimalPattern().format(count);

  /// Returns a discount percentage string e.g. "-20%".
  static String discountPercent(double original, double discounted) {
    if (original <= 0) return '';
    final percent = ((original - discounted) / original * 100).round();
    return '-$percent%';
  }
}
