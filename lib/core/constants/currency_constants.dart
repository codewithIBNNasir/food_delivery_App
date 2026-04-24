import 'package:intl/intl.dart';

class CurrencyConstants {
  static final NumberFormat pkr = NumberFormat.currency(
    locale: 'en_PK',
    symbol: 'PKR ',
    decimalDigits: 0,
  );

  static String format(num value) => pkr.format(value);
}
