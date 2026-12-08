import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/inventory_filter.dart';
import '../../../models/product.dart';
import '../../../providers/analytics_provider.dart';
import '../../../providers/inventory_provider.dart';
import '../../../providers/preferences_provider.dart';
import '../../../providers/sales_provider.dart';
import '../../widgets/error_retry_view.dart';
import '../../widgets/kpi_card.dart';
import '../../widgets/stock_badge.dart';

/// Main overview screen showing KPIs, low-stock alerts, and recent sales.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(preferencesProvider);
    final productsAsync = ref.watch(inventoryProvider);
    final salesAsync = ref.watch(salesProvider);
    final summary = ref.watch(analyticsSummaryProvider);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/images/stockflow_logo.png',
                width: 30,
                height: 30,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    prefs.businessName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Text(
                    'StockFlow Operations',
                    style: TextStyle(
                      fontSize: 11,
                      color: StockFlowTheme.slateMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Record Sale',
            onPressed: () => context.push('/sales/new'),
            icon: const Icon(Icons.add_shopping_cart_outlined),
          ),
        ],
      ),
      body: productsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => ErrorRetryView(
          message: 'Failed to load dashboard data: $err',
          onRetry: () {
            ref.read(inventoryProvider.notifier).refresh();
            ref.read(salesProvider.notifier).refresh();
          },
        ),
        data: (products) {
          final alertProducts = products
              .where((p) => p.stockStatus != StockStatus.inStock)
              .toList()
            ..sort((a, b) => a.quantity.compareTo(b.quantity));

          final recentSales = salesAsync.valueOrNull ?? const [];

          return RefreshIndicator(
            onRefresh: () async {
              await Future.wait([
                ref.read(inventoryProvider.notifier).refresh(),
                ref.read(salesProvider.notifier).refresh(),
              ]);
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                GridView(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    mainAxisExtent: 132,
                  ),
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    KpiCard(
                      title: 'Inventory Value',
                      value: StockFormatters.formatCompactCurrency(
                        summary.inventoryRetailValue,
                        symbol: prefs.currencySymbol,
                      ),
                      subtitle: '${summary.totalSkus} SKUs • ${summary.totalUnitsInStock} units',
                      icon: const FaIcon(
                        FontAwesomeIcons.boxesStacked,
                        size: 16,
                        color: StockFlowTheme.primaryTeal,
                      ),
                      onTap: () => context.go('/inventory'),
                    ),
                    KpiCard(
                      title: 'Total Revenue',
                      value: StockFormatters.formatCompactCurrency(
                        summary.totalRevenue,
                        symbol: prefs.currencySymbol,
                      ),
                      subtitle: '${summary.totalTransactions} transactions',
                      accentColor: StockFlowTheme.successGreen,
                      icon: const FaIcon(
                        FontAwesomeIcons.chartLine,
                        size: 16,
                        color: StockFlowTheme.successGreen,
                      ),
                      onTap: () => context.go('/analytics'),
                    ),
                    KpiCard(
                      title: 'Low Stock Alerts',
                      value: '${summary.lowStockCount + summary.outOfStockCount}',
                      subtitle: '${summary.outOfStockCount} out of stock',
                      accentColor: StockFlowTheme.accentAmber,
                      icon: const Icon(
                        Icons.warning_amber_rounded,
                        size: 18,
                        color: StockFlowTheme.accentAmber,
                      ),
                      onTap: () {
                        ref.read(inventoryFilterProvider.notifier).state =
                            const InventoryFilter(
                              stockOption: StockFilterOption.lowStock,
                            );
                        context.go('/inventory');
                      },
                    ),
                    KpiCard(
                      title: 'Est. Gross Profit',
                      value: StockFormatters.formatCompactCurrency(
                        summary.totalProfit,
                        symbol: prefs.currencySymbol,
                      ),
                      subtitle: 'Across recorded sales',
                      accentColor: const Color(0xFF0284C7),
                      icon: const Icon(
                        Icons.savings_outlined,
                        size: 18,
                        color: Color(0xFF0284C7),
                      ),
                      onTap: () => context.go('/sales'),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => context.push('/sales/new'),
                        icon: const Icon(Icons.point_of_sale),
                        label: const Text('Record Sale'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () => context.push('/inventory/add'),
                        icon: const Icon(Icons.add_box_outlined),
                        label: const Text('Add Product'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                _SectionHeader(
                  title: 'Attention Needed',
                  actionLabel: 'View Inventory',
                  onAction: () => context.go('/inventory'),
                ),
                const SizedBox(height: 10),
                if (alertProducts.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Icon(
                            Icons.check_circle_outline,
                            color: StockFlowTheme.successGreen,
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'All products are comfortably above their reorder thresholds.',
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ...alertProducts.take(4).map(
                    (product) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Card(
                        child: ListTile(
                          onTap: () =>
                              context.push('/inventory/detail/${product.id}'),
                          title: Text(
                            product.name,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            'SKU: ${product.sku} • Reorder at ${product.reorderThreshold}',
                          ),
                          trailing: StockBadge(
                            status: product.stockStatus,
                            quantity: product.quantity,
                          ),
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 20),
                _SectionHeader(
                  title: 'Recent Sales',
                  actionLabel: 'History',
                  onAction: () => context.go('/sales'),
                ),
                const SizedBox(height: 10),
                if (recentSales.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('No sales recorded yet.'),
                    ),
                  )
                else
                  ...recentSales.take(3).map(
                    (sale) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: StockFlowTheme.primaryTeal
                                .withValues(alpha: 0.12),
                            child: const Icon(
                              Icons.receipt_long_outlined,
                              color: StockFlowTheme.primaryTeal,
                              size: 20,
                            ),
                          ),
                          title: Text(
                            sale.customerName ?? 'Walk-in Customer',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            '${sale.totalUnits} items • ${StockFormatters.formatDateTime(sale.createdAt)}',
                          ),
                          trailing: Text(
                            StockFormatters.formatCurrency(
                              sale.totalAmount,
                              symbol: prefs.currencySymbol,
                            ),
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: StockFlowTheme.slateInk,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: StockFlowTheme.slateInk,
          ),
        ),
        TextButton(
          onPressed: onAction,
          child: Text(actionLabel),
        ),
      ],
    );
  }
}
