import 'package:uuid/uuid.dart';

import '../../core/errors/app_exception.dart';
import '../../models/inventory_filter.dart';
import '../../models/product.dart';
import '../datasources/local_storage_service.dart';

/// Repository responsible for managing inventory products and stock levels.
class InventoryRepository {
  InventoryRepository({
    required LocalStorageService storage,
    Uuid? uuid,
  }) : _storage = storage,
       _uuid = uuid ?? const Uuid();

  final LocalStorageService _storage;
  final Uuid _uuid;

  Future<List<Product>> getAllProducts() async {
    final products = await _storage.loadProducts();
    products.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return products;
  }

  Future<Product> getProductById(String id) async {
    final product = await _storage.getProductById(id);
    if (product == null) {
      throw NotFoundException('Product with id "$id" was not found.');
    }
    return product;
  }

  Future<List<Product>> filterProducts(InventoryFilter filter) async {
    final products = await getAllProducts();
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
    _validateProductFields(
      sku: sku,
      name: name,
      category: category,
      costPrice: costPrice,
      sellingPrice: sellingPrice,
      quantity: quantity,
      reorderThreshold: reorderThreshold,
    );

    final product = Product(
      id: _uuid.v4(),
      sku: sku.trim().toUpperCase(),
      name: name.trim(),
      category: category.trim(),
      costPrice: costPrice,
      sellingPrice: sellingPrice,
      quantity: quantity,
      reorderThreshold: reorderThreshold,
      supplier: supplier?.trim().isEmpty == true ? null : supplier?.trim(),
      imageUrl: imageUrl?.trim().isEmpty == true ? null : imageUrl?.trim(),
      updatedAt: DateTime.now(),
    );

    await _storage.saveProduct(product);
    return product;
  }

  Future<Product> updateProduct(Product product) async {
    final existing = await _storage.getProductById(product.id);
    if (existing == null) {
      throw NotFoundException('Cannot update missing product "${product.id}".');
    }
    _validateProductFields(
      sku: product.sku,
      name: product.name,
      category: product.category,
      costPrice: product.costPrice,
      sellingPrice: product.sellingPrice,
      quantity: product.quantity,
      reorderThreshold: product.reorderThreshold,
    );

    final updated = product.copyWith(
      sku: product.sku.trim().toUpperCase(),
      name: product.name.trim(),
      category: product.category.trim(),
      updatedAt: DateTime.now(),
    );
    await _storage.saveProduct(updated);
    return updated;
  }

  Future<Product> adjustStock(String productId, int delta) async {
    final existing = await getProductById(productId);
    final nextQuantity = existing.quantity + delta;
    if (nextQuantity < 0) {
      throw InsufficientStockException(
        productName: existing.name,
        requested: -delta,
        available: existing.quantity,
      );
    }
    final updated = existing.copyWith(
      quantity: nextQuantity,
      updatedAt: DateTime.now(),
    );
    await _storage.saveProduct(updated);
    return updated;
  }

  Future<void> deleteProduct(String id) async {
    final existing = await _storage.getProductById(id);
    if (existing == null) {
      throw NotFoundException('Product "$id" no longer exists.');
    }
    await _storage.deleteProduct(id);
  }

  void _validateProductFields({
    required String sku,
    required String name,
    required String category,
    required double costPrice,
    required double sellingPrice,
    required int quantity,
    required int reorderThreshold,
  }) {
    if (sku.trim().isEmpty) {
      throw const ValidationException('Product SKU is required.');
    }
    if (name.trim().length < 2) {
      throw const ValidationException('Product name must be at least 2 characters.');
    }
    if (category.trim().isEmpty) {
      throw const ValidationException('Product category is required.');
    }
    if (costPrice < 0 || sellingPrice <= 0) {
      throw const ValidationException('Prices must be valid positive values.');
    }
    if (quantity < 0) {
      throw const ValidationException('Quantity cannot be negative.');
    }
    if (reorderThreshold < 0) {
      throw const ValidationException('Reorder threshold cannot be negative.');
    }
  }
}
