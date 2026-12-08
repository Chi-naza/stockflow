import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/inventory_filter.dart';
import '../models/product.dart';
import 'repository_providers.dart';

final inventoryFilterProvider = StateProvider<InventoryFilter>(
  (ref) => const InventoryFilter(),
);

/// Manages the persisted inventory catalog and mutations.
class InventoryNotifier extends AsyncNotifier<List<Product>> {
  @override
  Future<List<Product>> build() async {
    return ref.watch(inventoryRepositoryProvider).getAllProducts();
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => ref.read(inventoryRepositoryProvider).getAllProducts(),
    );
  }

  Future<Product> addProduct({
    required String sku,
    required String name,
    required String category,
    required double costPrice,
    required double sellingPrice,
    required int quantity,
    required int reorderThreshold,
    String? supplier,
    String? imageUrl,
  }) async {
    final repo = ref.read(inventoryRepositoryProvider);
    final created = await repo.addProduct(
      sku: sku,
      name: name,
      category: category,
      costPrice: costPrice,
      sellingPrice: sellingPrice,
      quantity: quantity,
      reorderThreshold: reorderThreshold,
      supplier: supplier,
      imageUrl: imageUrl,
    );
    await refresh();
    return created;
  }

  Future<Product> updateProduct(Product product) async {
    final repo = ref.read(inventoryRepositoryProvider);
    final updated = await repo.updateProduct(product);
    await refresh();
    return updated;
  }

  Future<Product> adjustStock(String productId, int delta) async {
    final repo = ref.read(inventoryRepositoryProvider);
    final updated = await repo.adjustStock(productId, delta);
    await refresh();
    return updated;
  }

  Future<void> deleteProduct(String id) async {
    final repo = ref.read(inventoryRepositoryProvider);
    await repo.deleteProduct(id);
    await refresh();
  }
}

final inventoryProvider =
    AsyncNotifierProvider<InventoryNotifier, List<Product>>(
      InventoryNotifier.new,
    );

/// Derived filtered list of products matching the active search & filter state.
final filteredInventoryProvider = Provider<AsyncValue<List<Product>>>((ref) {
  final productsAsync = ref.watch(inventoryProvider);
  final filter = ref.watch(inventoryFilterProvider);

  return productsAsync.whenData((products) {
    final query = filter.searchQuery.trim().toLowerCase();
    return products.where((product) {
      if (filter.category != null &&
          filter.category!.isNotEmpty &&
          product.category != filter.category) {
        return false;
      }

      switch (filter.stockOption) {
        case StockFilterOption.all:
          break;
        case StockFilterOption.inStock:
          if (product.stockStatus != StockStatus.inStock) return false;
        case StockFilterOption.lowStock:
          if (product.stockStatus != StockStatus.lowStock) return false;
        case StockFilterOption.outOfStock:
          if (product.stockStatus != StockStatus.outOfStock) return false;
      }

      if (query.isEmpty) return true;
      return product.name.toLowerCase().contains(query) ||
          product.sku.toLowerCase().contains(query) ||
          product.category.toLowerCase().contains(query) ||
          (product.supplier?.toLowerCase().contains(query) ?? false);
    }).toList();
  });
});

/// Distinct sorted categories available in the current inventory.
final inventoryCategoriesProvider = Provider<List<String>>((ref) {
  final products = ref.watch(inventoryProvider).valueOrNull ?? const [];
  final categories = products.map((p) => p.category).toSet().toList()..sort();
  return categories;
});

final productByIdProvider = Provider.family<Product?, String>((ref, id) {
  final products = ref.watch(inventoryProvider).valueOrNull ?? const [];
  for (final product in products) {
    if (product.id == id) return product;
  }
  return null;
});
