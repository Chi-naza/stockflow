import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/analytics_summary.dart';
import '../models/product.dart';
import 'inventory_provider.dart';
import 'sales_provider.dart';

/// Computes live revenue and inventory analytics from persisted state.
final analyticsSummaryProvider = Provider<AnalyticsSummary>((ref) {
  final products = ref.watch(inventoryProvider).valueOrNull ?? const [];
  final sales = ref.watch(salesProvider).valueOrNull ?? const [];

  final totalSkus = products.length;
  final totalUnits = products.fold<int>(0, (sum, p) => sum + p.quantity);
  final lowStockCount = products
      .where((p) => p.stockStatus == StockStatus.lowStock)
      .length;
  final outOfStockCount = products
      .where((p) => p.stockStatus == StockStatus.outOfStock)
      .length;
  final retailValue = products.fold<double>(
    0,
    (sum, p) => sum + p.retailValue,
  );
  final costValue = products.fold<double>(0, (sum, p) => sum + p.costValue);

  final totalRevenue = sales.fold<double>(0, (sum, s) => sum + s.totalAmount);
  final totalProfit = sales.fold<double>(
    0,
    (sum, s) => sum + s.estimatedProfit,
  );

  // Build 7-day rolling revenue series ending today.
  final today = DateTime.now();
  final todayDate = DateTime(today.year, today.month, today.day);
  final dailySeries = List<DailyRevenuePoint>.generate(7, (index) {
    final day = todayDate.subtract(Duration(days: 6 - index));
    final daySales = sales.where((sale) {
      final created = sale.createdAt;
      return created.year == day.year &&
          created.month == day.month &&
          created.day == day.day;
    }).toList();
    final dayRevenue = daySales.fold<double>(
      0,
      (sum, s) => sum + s.totalAmount,
    );
    return DailyRevenuePoint(
      date: day,
      revenue: dayRevenue,
      transactionCount: daySales.length,
    );
  });

  // Aggregate inventory value by category.
  final categoryValues = <String, double>{};
  final categoryCounts = <String, int>{};
  for (final product in products) {
    categoryValues[product.category] =
        (categoryValues[product.category] ?? 0) + product.retailValue;
    categoryCounts[product.category] =
        (categoryCounts[product.category] ?? 0) + 1;
  }

  final categoryBreakdown = categoryValues.entries
      .map(
        (entry) => CategoryShare(
          category: entry.key,
          inventoryValue: entry.value,
          productCount: categoryCounts[entry.key] ?? 0,
        ),
      )
      .toList()
    ..sort((a, b) => b.inventoryValue.compareTo(a.inventoryValue));

  return AnalyticsSummary(
    totalSkus: totalSkus,
    totalUnitsInStock: totalUnits,
    lowStockCount: lowStockCount,
    outOfStockCount: outOfStockCount,
    inventoryRetailValue: retailValue,
    inventoryCostValue: costValue,
    totalRevenue: totalRevenue,
    totalProfit: totalProfit,
    totalTransactions: sales.length,
    dailyRevenueSeries: dailySeries,
    categoryBreakdown: categoryBreakdown,
  );
});
