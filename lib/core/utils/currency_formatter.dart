import 'package:intl/intl.dart';

class CurrencyFormatter {
  CurrencyFormatter._();

  static final _format = NumberFormat('#,##0', 'en_us');

  // format like 1200 -> LKR 1,200
  static String format(double amount) => 'LKR ${_format.format(amount)}';
}
