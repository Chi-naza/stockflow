import 'package:hive/hive.dart';

import '../../models/product.dart';
import '../../models/sale.dart';
import 'hive_entities.dart';

/// Persistence abstraction for inventory products and sales transactions.
abstract class LocalStorageService {
  Future<List<Product>> loadProducts();
  Future<Product?> getProductById(String id);
  Future<void> saveProduct(Product product);
  Future<void> saveProducts(List<Product> products);
  Future<void> deleteProduct(String id);

  Future<List<SaleTransaction>> loadSales();
  Future<void> saveSale(SaleTransaction sale);
  Future<void> saveSales(List<SaleTransaction> sales);
  Future<void> clearAll();
}

/// Hive-backed local storage implementation.
class HiveLocalStorageService implements LocalStorageService {
  HiveLocalStorageService({
    required Box<ProductHiveEntity> productsBox,
    required Box<SaleTransactionHiveEntity> salesBox,
  }) : _productsBox = productsBox,
       _salesBox = salesBox;

  final Box<ProductHiveEntity> _productsBox;
  final Box<SaleTransactionHiveEntity> _salesBox;

  @override
  Future<List<Product>> loadProducts() async {
    return _productsBox.values.map((e) => e.toDomain()).toList();
  }

  @override
  Future<Product?> getProductById(String id) async {
    return _productsBox.get(id)?.toDomain();
  }

  @override
  Future<void> saveProduct(Product product) async {
    await _productsBox.put(product.id, ProductHiveEntity.fromDomain(product));
  }

  @override
  Future<void> saveProducts(List<Product> products) async {
    final map = <String, ProductHiveEntity>{
      for (final product in products)
        product.id: ProductHiveEntity.fromDomain(product),
    };
    await _productsBox.putAll(map);
  }

  @override
  Future<void> deleteProduct(String id) async {
    await _productsBox.delete(id);
  }

  @override
  Future<List<SaleTransaction>> loadSales() async {
    final list = _salesBox.values.map((e) => e.toDomain()).toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  Future<void> saveSale(SaleTransaction sale) async {
    await _salesBox.put(sale.id, SaleTransactionHiveEntity.fromDomain(sale));
  }

  @override
  Future<void> saveSales(List<SaleTransaction> sales) async {
    final map = <String, SaleTransactionHiveEntity>{
      for (final sale in sales)
        sale.id: SaleTransactionHiveEntity.fromDomain(sale),
    };
    await _salesBox.putAll(map);
  }

  @override
  Future<void> clearAll() async {
    await _productsBox.clear();
    await _salesBox.clear();
  }
}

/// Lightweight in-memory storage used in unit and widget tests.
class InMemoryLocalStorageService implements LocalStorageService {
  InMemoryLocalStorageService({
    List<Product>? initialProducts,
    List<SaleTransaction>? initialSales,
  }) : _products = {
         for (final p in initialProducts ?? const <Product>[]) p.id: p,
       },
       _sales = {
         for (final s in initialSales ?? const <SaleTransaction>[]) s.id: s,
       };

  final Map<String, Product> _products;
  final Map<String, SaleTransaction> _sales;

  @override
  Future<List<Product>> loadProducts() async => _products.values.toList();

  @override
  Future<Product?> getProductById(String id) async => _products[id];

  @override
  Future<void> saveProduct(Product product) async {
    _products[product.id] = product;
  }

  @override
  Future<void> saveProducts(List<Product> products) async {
    for (final p in products) {
      _products[p.id] = p;
    }
  }

  @override
  Future<void> deleteProduct(String id) async {
    _products.remove(id);
  }

  @override
  Future<List<SaleTransaction>> loadSales() async {
    final list = _sales.values.toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  Future<void> saveSale(SaleTransaction sale) async {
    _sales[sale.id] = sale;
  }

  @override
  Future<void> saveSales(List<SaleTransaction> sales) async {
    for (final s in sales) {
      _sales[s.id] = s;
    }
  }

  @override
  Future<void> clearAll() async {
    _products.clear();
    _sales.clear();
  }
}
