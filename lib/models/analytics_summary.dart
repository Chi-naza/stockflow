import 'package:equatable/equatable.dart';

class DailyRevenuePoint extends Equatable {
  const DailyRevenuePoint({
    required this.date,
    required this.revenue,
    required this.transactionCount,
  });

  final DateTime date;
  final double revenue;
  final int transactionCount;

  @override
  List<Object?> get props => [date, revenue, transactionCount];
}

class CategoryShare extends Equatable {
  const CategoryShare({
    required this.category,
    required this.inventoryValue,
    required this.productCount,
  });

  final String category;
  final double inventoryValue;
  final int productCount;

  @override
  List<Object?> get props => [category, inventoryValue, productCount];
}

/// Aggregated business metrics displayed on Dashboard and Analytics screens.
class AnalyticsSummary extends Equatable {
  const AnalyticsSummary({
    required this.totalSkus,
    required this.totalUnitsInStock,
    required this.lowStockCount,
    required this.outOfStockCount,
    required this.inventoryRetailValue,
    required this.inventoryCostValue,
    required this.totalRevenue,
    required this.totalProfit,
    required this.totalTransactions,
    required this.dailyRevenueSeries,
    required this.categoryBreakdown,
  });

  final int totalSkus;
  final int totalUnitsInStock;
  final int lowStockCount;
  final int outOfStockCount;
  final double inventoryRetailValue;
  final double inventoryCostValue;
  final double totalRevenue;
  final double totalProfit;
  final int totalTransactions;
  final List<DailyRevenuePoint> dailyRevenueSeries;
  final List<CategoryShare> categoryBreakdown;

  @override
  List<Object?> get props => [
    totalSkus,
    totalUnitsInStock,
    lowStockCount,
    outOfStockCount,
    inventoryRetailValue,
    inventoryCostValue,
    totalRevenue,
    totalProfit,
    totalTransactions,
    dailyRevenueSeries,
    categoryBreakdown,
  ];
}
