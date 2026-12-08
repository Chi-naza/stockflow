import 'package:equatable/equatable.dart';

enum StockFilterOption {
  all,
  inStock,
  lowStock,
  outOfStock,
}

extension StockFilterLabel on StockFilterOption {
  String get label => switch (this) {
    StockFilterOption.all => 'All',
    StockFilterOption.inStock => 'In Stock',
    StockFilterOption.lowStock => 'Low Stock',
    StockFilterOption.outOfStock => 'Out of Stock',
  };
}

/// Active search and filter parameters for inventory browsing.
class InventoryFilter extends Equatable {
  const InventoryFilter({
    this.searchQuery = '',
    this.category,
    this.stockOption = StockFilterOption.all,
  });

  final String searchQuery;
  final String? category;
  final StockFilterOption stockOption;

  InventoryFilter copyWith({
    String? searchQuery,
    String? category,
    bool clearCategory = false,
    StockFilterOption? stockOption,
  }) {
    return InventoryFilter(
      searchQuery: searchQuery ?? this.searchQuery,
      category: clearCategory ? null : (category ?? this.category),
      stockOption: stockOption ?? this.stockOption,
    );
  }

  @override
  List<Object?> get props => [searchQuery, category, stockOption];
}
