import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/inventory_filter.dart';
import '../../../providers/inventory_provider.dart';
import '../../../providers/preferences_provider.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/error_retry_view.dart';
import '../../widgets/product_thumbnail.dart';
import '../../widgets/stock_badge.dart';

/// Searchable, filterable inventory list screen.
class InventoryListScreen extends ConsumerStatefulWidget {
  const InventoryListScreen({super.key});

  @override
  ConsumerState<InventoryListScreen> createState() =>
      _InventoryListScreenState();
}

class _InventoryListScreenState extends ConsumerState<InventoryListScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: ref.read(inventoryFilterProvider).searchQuery,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(inventoryFilterProvider);
    final categories = ref.watch(inventoryCategoriesProvider);
    final filteredAsync = ref.watch(filteredInventoryProvider);
    final prefs = ref.watch(preferencesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventory'),
        actions: [
          if (filter.searchQuery.isNotEmpty ||
              filter.category != null ||
              filter.stockOption != StockFilterOption.all)
            TextButton(
              onPressed: () {
                _searchController.clear();
                ref.read(inventoryFilterProvider.notifier).state =
                    const InventoryFilter();
              },
              child: const Text('Reset'),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'inventory_add_fab',
        onPressed: () => context.push('/inventory/add'),
        icon: const Icon(Icons.add),
        label: const Text('Add Product'),
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search by name, SKU, or supplier...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: filter.searchQuery.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              ref.read(inventoryFilterProvider.notifier).state =
                                  filter.copyWith(searchQuery: '');
                            },
                            icon: const Icon(Icons.clear),
                          )
                        : null,
                  ),
                  onChanged: (value) {
                    ref.read(inventoryFilterProvider.notifier).state = filter
                        .copyWith(searchQuery: value);
                  },
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 36,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      for (final option in StockFilterOption.values)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(option.label),
                            selected: filter.stockOption == option,
                            onSelected: (_) {
                              ref.read(inventoryFilterProvider.notifier).state =
                                  filter.copyWith(stockOption: option);
                            },
                          ),
                        ),
                    ],
                  ),
                ),
                if (categories.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String?>(
                    initialValue: filter.category,
                    decoration: const InputDecoration(
                      labelText: 'Category',
                      isDense: true,
                    ),
                    items: [
                      const DropdownMenuItem<String?>(
                        value: null,
                        child: Text('All Categories'),
                      ),
                      ...categories.map(
                        (cat) => DropdownMenuItem<String?>(
                          value: cat,
                          child: Text(cat),
                        ),
                      ),
                    ],
                    onChanged: (selected) {
                      ref.read(inventoryFilterProvider.notifier).state = filter
                          .copyWith(
                            category: selected,
                            clearCategory: selected == null,
                          );
                    },
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: filteredAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => ErrorRetryView(
                message: 'Could not load inventory: $err',
                onRetry: () => ref.read(inventoryProvider.notifier).refresh(),
              ),
              data: (products) {
                if (products.isEmpty) {
                  return EmptyStateView(
                    title: 'No matching products',
                    message:
                        'Adjust your search or filters, or add a new item to inventory.',
                    actionLabel: 'Add Product',
                    onAction: () => context.push('/inventory/add'),
                  );
                }
                return RefreshIndicator(
                  onRefresh: () =>
                      ref.read(inventoryProvider.notifier).refresh(),
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
                    itemCount: products.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final product = products[index];
                      return Card(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () =>
                              context.push('/inventory/detail/${product.id}'),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                ProductThumbnail(
                                  category: product.category,
                                  imageUrl: product.imageUrl,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        product.name,
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                          color: StockFlowTheme.slateInk,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${product.sku} • ${product.category}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: StockFlowTheme.slateMuted,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Row(
                                        children: [
                                          StockBadge(
                                            status: product.stockStatus,
                                            quantity: product.quantity,
                                          ),
                                          const Spacer(),
                                          Text(
                                            StockFormatters.formatCurrency(
                                              product.sellingPrice,
                                              symbol: prefs.currencySymbol,
                                            ),
                                            style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w700,
                                              color: StockFlowTheme.slateInk,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
