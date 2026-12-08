import 'dart:convert';

import 'package:flutter/services.dart';

import '../../models/product.dart';
import '../../models/sale.dart';

/// Loads initial demo products and historical sales for first-time launch.
class SeedCatalogLoader {
  SeedCatalogLoader({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;

  Future<List<Product>> loadSeedProducts() async {
    final rawJson = await _bundle.loadString('assets/data/seed_catalog.json');
    final decoded = jsonDecode(rawJson) as Map<String, dynamic>;
    final items = decoded['products'] as List<dynamic>;
    final now = DateTime.now();

    return items
        .map((entry) {
          final map = Map<String, dynamic>.from(entry as Map);
          return Product.fromJson(map).copyWith(updatedAt: now);
        })
        .toList();
  }

  List<SaleTransaction> buildInitialSampleSales(List<Product> products) {
    if (products.length < 3) {
      return const [];
    }
    final now = DateTime.now();
    final p0 = products[0];
    final p1 = products[1];
    final p2 = products[2];

    return [
      SaleTransaction(
        id: 'sale-seed-001',
        items: [
          SaleItem(
            productId: p0.id,
            productName: p0.name,
            category: p0.category,
            quantity: 2,
            unitPrice: p0.sellingPrice,
            unitCost: p0.costPrice,
          ),
          SaleItem(
            productId: p2.id,
            productName: p2.name,
            category: p2.category,
            quantity: 3,
            unitPrice: p2.sellingPrice,
            unitCost: p2.costPrice,
          ),
        ],
        subtotal: p0.sellingPrice * 2 + p2.sellingPrice * 3,
        taxAmount: (p0.sellingPrice * 2 + p2.sellingPrice * 3) * 0.075,
        totalAmount: (p0.sellingPrice * 2 + p2.sellingPrice * 3) * 1.075,
        paymentMethod: PaymentMethod.card,
        createdAt: now.subtract(const Duration(days: 2, hours: 3)),
        customerName: 'Maya Lin',
      ),
      SaleTransaction(
        id: 'sale-seed-002',
        items: [
          SaleItem(
            productId: p1.id,
            productName: p1.name,
            category: p1.category,
            quantity: 1,
            unitPrice: p1.sellingPrice,
            unitCost: p1.costPrice,
          ),
        ],
        subtotal: p1.sellingPrice,
        taxAmount: p1.sellingPrice * 0.075,
        totalAmount: p1.sellingPrice * 1.075,
        paymentMethod: PaymentMethod.cash,
        createdAt: now.subtract(const Duration(days: 1, hours: 5)),
        customerName: 'Walk-in Customer',
      ),
    ];
  }
}
