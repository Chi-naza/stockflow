import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/repositories/sales_repository.dart';
import '../../../models/product.dart';
import '../../../models/sale.dart';
import '../../../providers/inventory_provider.dart';
import '../../../providers/preferences_provider.dart';
import '../../../providers/sales_provider.dart';

/// POS checkout screen to select products, validate stock, and record a sale.
class RecordSaleScreen extends ConsumerStatefulWidget {
  const RecordSaleScreen({super.key});

  @override
  ConsumerState<RecordSaleScreen> createState() => _RecordSaleScreenState();
}

class _RecordSaleScreenState extends ConsumerState<RecordSaleScreen> {
  final Map<String, int> _cart = {};
  final TextEditingController _customerController = TextEditingController();
  PaymentMethod _paymentMethod = PaymentMethod.cash;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _customerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(inventoryProvider);
    final prefs = ref.watch(preferencesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Record Sale'),
      ),
      body: productsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error loading products: $err')),
        data: (products) {
          final availableProducts =
              products.where((p) => p.quantity > 0).toList();

          double subtotal = 0;
          for (final entry in _cart.entries) {
            final match = products.cast<Product?>().firstWhere(
              (p) => p?.id == entry.key,
              orElse: () => null,
            );
            if (match != null) {
              subtotal += match.sellingPrice * entry.value;
            }
          }
          final tax = subtotal * (prefs.taxRatePercent / 100.0);
          final total = subtotal + tax;

          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    TextField(
                      controller: _customerController,
                      decoration: const InputDecoration(
                        labelText: 'Customer Name (optional)',
                        hintText: 'Walk-in Customer',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<PaymentMethod>(
                      initialValue: _paymentMethod,
                      decoration: const InputDecoration(
                        labelText: 'Payment Method',
                        prefixIcon: Icon(Icons.payments_outlined),
                      ),
                      items: PaymentMethod.values
                          .map(
                            (m) => DropdownMenuItem(
                              value: m,
                              child: Text(m.displayName),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _paymentMethod = value);
                        }
                      },
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Select Products',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (availableProducts.isEmpty)
                      const Card(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Text('No in-stock products available to sell.'),
                        ),
                      )
                    else
                      ...availableProducts.map((product) {
                        final selectedQty = _cart[product.id] ?? 0;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          product.name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${StockFormatters.formatCurrency(product.sellingPrice, symbol: prefs.currencySymbol)} • ${product.quantity} available',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: StockFlowTheme.slateMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: selectedQty > 0
                                        ? () {
                                            setState(() {
                                              if (selectedQty <= 1) {
                                                _cart.remove(product.id);
                                              } else {
                                                _cart[product.id] =
                                                    selectedQty - 1;
                                              }
                                            });
                                          }
                                        : null,
                                    icon: const Icon(
                                      Icons.remove_circle_outline,
                                    ),
                                  ),
                                  SizedBox(
                                    width: 28,
                                    child: Text(
                                      '$selectedQty',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: selectedQty < product.quantity
                                        ? () {
                                            setState(() {
                                              _cart[product.id] =
                                                  selectedQty + 1;
                                            });
                                          }
                                        : null,
                                    icon: const Icon(
                                      Icons.add_circle_outline,
                                      color: StockFlowTheme.primaryTeal,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    top: BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Subtotal'),
                          Text(
                            StockFormatters.formatCurrency(
                              subtotal,
                              symbol: prefs.currencySymbol,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Tax (${prefs.taxRatePercent.toStringAsFixed(1)}%)',
                          ),
                          Text(
                            StockFormatters.formatCurrency(
                              tax,
                              symbol: prefs.currencySymbol,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            StockFormatters.formatCurrency(
                              total,
                              symbol: prefs.currencySymbol,
                            ),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: StockFlowTheme.primaryTeal,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _cart.isEmpty || _isSubmitting
                              ? null
                              : _submitSale,
                          child: _isSubmitting
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text('Complete Sale'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _submitSale() async {
    setState(() => _isSubmitting = true);
    try {
      final entries = _cart.entries
          .map((e) => SaleCartEntry(productId: e.key, quantity: e.value))
          .toList();

      await ref.read(salesProvider.notifier).recordSale(
        cartEntries: entries,
        paymentMethod: _paymentMethod,
        customerName: _customerController.text,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sale recorded and inventory updated.'),
          ),
        );
        context.pop();
      }
    } on AppException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }
}
