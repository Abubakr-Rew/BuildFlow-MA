import 'package:intl/intl.dart';

/// Amounts and quantities as people write them in Russian: «112 500,50».
abstract final class NumberText {
  static final _amount = NumberFormat('#,##0.##', 'ru');
  static final _quantity = NumberFormat('#,##0.###', 'ru');
  static final _spaces = RegExp(r'\s');

  /// Money: up to two decimals, thousands apart.
  static String amount(double value) => _amount.format(value);

  /// A quantity: up to three decimals, thousands apart.
  static String quantity(double value) => _quantity.format(value);

  /// A number typed by hand: spaces are ignored, a comma is a decimal point;
  /// `null` for anything that isn't a plain number.
  static double? parse(String text) {
    final clean = text.replaceAll(_spaces, '').replaceAll(',', '.');
    if (!RegExp(r'^\d{1,12}(\.\d*)?$|^\.\d+$').hasMatch(clean)) return null;
    return double.tryParse(clean);
  }
}
