import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/sale.dart';
import '../../../providers/preferences_provider.dart';
import '../../../providers/sales_provider.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/error_retry_view.dart';

/// Displays recorded sales history with expandable line items and totals.
class SalesScreen extends ConsumerWidget {
  const SalesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final salesAsync = ref.watch(salesProvider);
    final prefs = ref.watch(preferencesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sales History'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'sales_record_fab',
        onPressed: () => context.push('/sales/new'),
        icon: const Icon(Icons.add_shopping_cart),
        label: const Text('Record Sale'),
      ),
      body: salesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => ErrorRetryView(
          message: 'Failed to load sales history: $err',
          onRetry: () => ref.read(salesProvider.notifier).refresh(),
        ),
        data: (sales) {
          if (sales.isEmpty) {
            return EmptyStateView(
              title: 'No sales recorded yet',
              message:
                  'Record your first checkout to automatically deduct inventory and track revenue.',
              actionLabel: 'Record Sale',
              onAction: () => context.push('/sales/new'),
            );
          }

          final totalRevenue = sales.fold<double>(
            0,
            (sum, s) => sum + s.totalAmount,
          );

          return Column(
            children: [
              Container(
                width: double.infinity,
                color: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${sales.length} Transactions',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: StockFlowTheme.slateMuted,
                      ),
                    ),
                    Text(
                      'Total: ${StockFormatters.formatCurrency(totalRevenue, symbol: prefs.currencySymbol)}',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: StockFlowTheme.primaryTeal,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => ref.read(salesProvider.notifier).refresh(),
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
                    itemCount: sales.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final sale = sales[index];
                      return Card(
                        child: ExpansionTile(
                          tilePadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 4,
                          ),
                          childrenPadding: const EdgeInsets.fromLTRB(
                            14,
                            0,
                            14,
                            12,
                          ),
                          leading: CircleAvatar(
                            backgroundColor: StockFlowTheme.primaryTeal
                                .withValues(alpha: 0.12),
                            child: const Icon(
                              Icons.receipt_outlined,
                              color: StockFlowTheme.primaryTeal,
                              size: 20,
                            ),
                          ),
                          title: Text(
                            sale.customerName ?? 'Walk-in Customer',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            '${StockFormatters.formatDateTime(sale.createdAt)} • ${sale.paymentMethod.displayName}',
                            style: const TextStyle(fontSize: 12),
                          ),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                StockFormatters.formatCurrency(
                                  sale.totalAmount,
                                  symbol: prefs.currencySymbol,
                                ),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                              Text(
                                '${sale.totalUnits} units',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: StockFlowTheme.slateMuted,
                                ),
                              ),
                            ],
                          ),
                          children: [
                            const Divider(),
                            ...sale.items.map(
                              (item) => Padding(
                                padding: const EdgeInsets.symmetric(vertical: 4),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '${item.quantity}x ${item.productName}',
                                        style: const TextStyle(fontSize: 13),
                                      ),
                                    ),
                                    Text(
                                      StockFormatters.formatCurrency(
                                        item.lineTotal,
                                        symbol: prefs.currencySymbol,
                                      ),
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Tax (${StockFormatters.formatCurrency(sale.taxAmount, symbol: prefs.currencySymbol)})',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: StockFlowTheme.slateMuted,
                                  ),
                                ),
                                Text(
                                  'Est. Profit: ${StockFormatters.formatCurrency(sale.estimatedProfit, symbol: prefs.currencySymbol)}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: StockFlowTheme.successGreen,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
