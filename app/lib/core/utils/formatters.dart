import 'package:intl/intl.dart';

/// Formatting utilities for currency, dates, and percentages.
class Formatters {
  Formatters._();

  static final _currencyFormat = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  static final _compactCurrency = NumberFormat.compactCurrency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 1,
  );

  static final _dateFormat = DateFormat('dd MMM yyyy');
  static final _dateTimeFormat = DateFormat('dd MMM yyyy, hh:mm a');
  static final _timeFormat = DateFormat('hh:mm a');

  /// Format amount as ₹1,234.56
  static String currency(double amount) => _currencyFormat.format(amount);

  /// Format amount as ₹1.2K
  static String compactCurrency(double amount) =>
      _compactCurrency.format(amount);

  /// Format date as "04 Jul 2026"
  static String date(DateTime dt) => _dateFormat.format(dt);

  /// Format as "04 Jul 2026, 10:30 AM"
  static String dateTime(DateTime dt) => _dateTimeFormat.format(dt);

  /// Format as "10:30 AM"
  static String time(DateTime dt) => _timeFormat.format(dt);

  /// Format percentage: 18.0 → "18%"
  static String percent(double value) => '${value.toStringAsFixed(0)}%';

  /// Format quantity: 150 → "150 units"
  static String quantity(int qty) => '$qty ${qty == 1 ? 'unit' : 'units'}';

  /// Format order ID: #ORD-abc123
  static String orderId(String id) =>
      '#ORD-${id.substring(0, 6).toUpperCase()}';
}
