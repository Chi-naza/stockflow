import 'package:intl/intl.dart';
import 'package:tuple/tuple.dart';

/// Currency, date, and metric formatting helpers used across StockFlow.
class StockFormatters {
  StockFormatters._();

  static String formatCurrency(
    double amount, {
    String symbol = '\$',
    int decimalDigits = 2,
  }) {
    final formatter = NumberFormat.currency(
      symbol: symbol,
      decimalDigits: decimalDigits,
    );
    return formatter.format(amount);
  }

  static String formatCompactCurrency(double amount, {String symbol = '\$'}) {
    final formatter = NumberFormat.compactCurrency(
      symbol: symbol,
      decimalDigits: 1,
    );
    return formatter.format(amount);
  }

  static String formatDateTime(DateTime dateTime) {
    return DateFormat('MMM d, yyyy • HH:mm').format(dateTime);
  }

  static String formatShortDate(DateTime dateTime) {
    return DateFormat('MMM d').format(dateTime);
  }

  /// Computes gross margin amount and margin percentage as a pair.
  static Tuple2<double, double> computeMargin(double cost, double price) {
    if (price <= 0) {
      return const Tuple2<double, double>(0, 0);
    }
    final profit = price - cost;
    final pct = (profit / price) * 100;
    return Tuple2<double, double>(profit, pct);
  }
}
