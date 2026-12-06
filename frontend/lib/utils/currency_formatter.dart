import 'package:intl/intl.dart';

class CurrencyFormatter {
  static String format(num amount) {
    return NumberFormat("#,##0.00", "en_US").format(amount);
  }

  static String formatNoDecimals(num amount) {
    return NumberFormat("#,##0", "en_US").format(amount);
  }
}
