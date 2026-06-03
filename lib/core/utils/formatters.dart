import 'package:intl/intl.dart';

class Formatters {
  Formatters._();

  static final _currency = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  static String currency(double amount) => _currency.format(amount);

  static String rating(double value) => value.toStringAsFixed(1);
}
