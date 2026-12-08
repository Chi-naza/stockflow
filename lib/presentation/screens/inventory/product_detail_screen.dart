import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/utils/formatters.dart';
import '../../../providers/inventory_provider.dart';
import '../../../providers/preferences_provider.dart';
import '../../widgets/product_thumbnail.dart';
import '../../widgets/stock_badge.dart';

/// Product detail view with quick stock adjustments, edit, and delete.
class ProductDetailScreen extends ConsumerWidget {
  const ProductDetailScreen({
    super.key,
    required this.productId,
  });

  final String productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final product = ref.watch(productByIdProvider(productId));
    final prefs = ref.watch(preferencesProvider);

    if (product == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Product Details')),
        body: const Center(child: Text('Product could not be found.')),
      );
    }

    final marginTuple = StockFormatters.computeMargin(
      product.costPrice,
      product.sellingPrice,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Product Details'),
        actions: [
          IconButton(
            tooltip: 'Edit Product',
            onPressed: () => context.push('/inventory/edit/${product.id}'),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete Product',
            onPressed: () => _confirmDelete(context, ref, product.id, product.name),
            icon: const Icon(Icons.delete_outline, color: StockFlowTheme.dangerRed),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  ProductThumbnail(
                    category: product.category,
                    imageUrl: product.imageUrl,
                    size: 64,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: StockFlowTheme.slateInk,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'SKU: ${product.sku} • ${product.category}',
                          style: const TextStyle(
                            color: StockFlowTheme.slateMuted,
                          ),
                        ),
                        const SizedBox(height: 8),
                        StockBadge(
                          status: product.stockStatus,
                          quantity: product.quantity,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Quick Stock Adjustment',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      OutlinedButton.icon(
                        onPressed: product.quantity > 0
                            ? () => _adjust(context, ref, product.id, -1)
                            : null,
                        icon: const Icon(Icons.remove),
                        label: const Text('-1'),
                      ),
                      Text(
                        '${product.quantity} units',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: () => _adjust(context, ref, product.id, 1),
                        icon: const Icon(Icons.add),
                        label: const Text('+1'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: TextButton(
                      onPressed: () => _adjust(context, ref, product.id, 10),
                      child: const Text('Restock +10 units'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _DetailRow(
                    label: 'Selling Price',
                    value: StockFormatters.formatCurrency(
                      product.sellingPrice,
                      symbol: prefs.currencySymbol,
                    ),
                  ),
                  const Divider(),
                  _DetailRow(
                    label: 'Cost Price',
                    value: StockFormatters.formatCurrency(
                      product.costPrice,
                      symbol: prefs.currencySymbol,
                    ),
                  ),
                  const Divider(),
                  _DetailRow(
                    label: 'Unit Margin',
                    value:
                        '${StockFormatters.formatCurrency(marginTuple.item1, symbol: prefs.currencySymbol)} (${marginTuple.item2.toStringAsFixed(1)}%)',
                  ),
                  const Divider(),
                  _DetailRow(
                    label: 'Reorder Threshold',
                    value: '${product.reorderThreshold} units',
                  ),
                  const Divider(),
                  _DetailRow(
                    label: 'Stock Retail Value',
                    value: StockFormatters.formatCurrency(
                      product.retailValue,
                      symbol: prefs.currencySymbol,
                    ),
                  ),
                  if (product.supplier != null) ...[
                    const Divider(),
                    _DetailRow(label: 'Supplier', value: product.supplier!),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _adjust(
    BuildContext context,
    WidgetRef ref,
    String id,
    int delta,
  ) async {
    try {
      await ref.read(inventoryProvider.notifier).adjustStock(id, delta);
    } on AppException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    String id,
    String name,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Product'),
        content: Text('Are you sure you want to remove "$name" from inventory?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: StockFlowTheme.dangerRed,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(inventoryProvider.notifier).deleteProduct(id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Product deleted.')),
        );
        context.pop();
      }
    }
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: StockFlowTheme.slateMuted)),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: StockFlowTheme.slateInk,
            ),
          ),
        ],
      ),
    );
  }
}
