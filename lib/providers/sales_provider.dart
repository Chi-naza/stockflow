import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/sales_repository.dart';
import '../models/sale.dart';
import 'inventory_provider.dart';
import 'preferences_provider.dart';
import 'repository_providers.dart';

/// Manages sales transaction history and coordinates inventory deduction on sale.
class SalesNotifier extends AsyncNotifier<List<SaleTransaction>> {
  @override
  Future<List<SaleTransaction>> build() async {
    return ref.watch(salesRepositoryProvider).getSalesHistory();
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => ref.read(salesRepositoryProvider).getSalesHistory(),
    );
  }

  Future<SaleTransaction> recordSale({
    required List<SaleCartEntry> cartEntries,
    required PaymentMethod paymentMethod,
    String? customerName,
    String? notes,
  }) async {
    final prefs = ref.read(preferencesProvider);
    final salesRepo = ref.read(salesRepositoryProvider);

    final transaction = await salesRepo.recordSale(
      cartEntries: cartEntries,
      taxRatePercent: prefs.taxRatePercent,
      paymentMethod: paymentMethod,
      customerName: customerName,
      notes: notes,
    );

    await Future.wait([
      ref.read(inventoryProvider.notifier).refresh(),
      refresh(),
    ]);
    return transaction;
  }
}

final salesProvider =
    AsyncNotifierProvider<SalesNotifier, List<SaleTransaction>>(
      SalesNotifier.new,
    );
