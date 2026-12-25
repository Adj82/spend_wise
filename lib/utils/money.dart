import 'package:intl/intl.dart';

final NumberFormat _rupees = NumberFormat.currency(
  locale: 'en_IN',
  symbol: '₹',
  decimalDigits: 2,
);

/// Writes an amount the Indian way, for example ₹1,25,000.00.
String formatRupees(double amount) => _rupees.format(amount);
