import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/app_exception.dart';
import '../../../providers/inventory_provider.dart';
import '../../../providers/preferences_provider.dart';

/// Add or edit an inventory product using `flutter_form_builder`.
class ProductFormScreen extends ConsumerStatefulWidget {
  const ProductFormScreen({
    super.key,
    this.productId,
  });

  final String? productId;

  @override
  ConsumerState<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends ConsumerState<ProductFormScreen> {
  final _formKey = GlobalKey<FormBuilderState>();
  bool _isSaving = false;

  static const _defaultCategories = <String>[
    'Beverages',
    'Bakery',
    'Dairy & Alternatives',
    'Packaging',
    'Equipment',
    'Pantry',
    'General',
  ];

  bool get _isEditing => widget.productId != null;

  @override
  Widget build(BuildContext context) {
    final existing = _isEditing
        ? ref.watch(productByIdProvider(widget.productId!))
        : null;
    final prefs = ref.watch(preferencesProvider);

    if (_isEditing && existing == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Edit Product')),
        body: const Center(child: Text('Product not found.')),
      );
    }

    final categoryOptions = {
      ..._defaultCategories,
      if (existing != null) existing.category,
    }.toList()
      ..sort();

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Product' : 'Add Product'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: FormBuilder(
          key: _formKey,
          initialValue: {
            'sku': existing?.sku ?? '',
            'name': existing?.name ?? '',
            'category': existing?.category ?? _defaultCategories.first,
            'costPrice': existing?.costPrice.toStringAsFixed(2) ?? '',
            'sellingPrice': existing?.sellingPrice.toStringAsFixed(2) ?? '',
            'quantity': existing?.quantity.toString() ?? '0',
            'reorderThreshold':
                (existing?.reorderThreshold ?? prefs.defaultReorderThreshold)
                    .toString(),
            'supplier': existing?.supplier ?? '',
            'imageUrl': existing?.imageUrl ?? '',
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FormBuilderTextField(
                name: 'sku',
                decoration: const InputDecoration(
                  labelText: 'SKU *',
                  hintText: 'e.g. CF-ESP-250',
                ),
                textCapitalization: TextCapitalization.characters,
                validator: FormBuilderValidators.compose([
                  FormBuilderValidators.required(
                    errorText: 'SKU is required',
                  ),
                  FormBuilderValidators.minLength(2),
                ]),
              ),
              const SizedBox(height: 14),
              FormBuilderTextField(
                name: 'name',
                decoration: const InputDecoration(
                  labelText: 'Product Name *',
                  hintText: 'e.g. Artisan Espresso Beans (250g)',
                ),
                validator: FormBuilderValidators.compose([
                  FormBuilderValidators.required(
                    errorText: 'Product name is required',
                  ),
                  FormBuilderValidators.minLength(2),
                ]),
              ),
              const SizedBox(height: 14),
              FormBuilderDropdown<String>(
                name: 'category',
                decoration: const InputDecoration(labelText: 'Category *'),
                items: categoryOptions
                    .map(
                      (cat) => DropdownMenuItem<String>(
                        value: cat,
                        child: Text(cat),
                      ),
                    )
                    .toList(),
                validator: FormBuilderValidators.required(),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: FormBuilderTextField(
                      name: 'costPrice',
                      decoration: InputDecoration(
                        labelText: 'Cost Price (${prefs.currencySymbol}) *',
                      ),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: FormBuilderValidators.compose([
                        FormBuilderValidators.required(),
                        FormBuilderValidators.numeric(),
                        FormBuilderValidators.min(0),
                      ]),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FormBuilderTextField(
                      name: 'sellingPrice',
                      decoration: InputDecoration(
                        labelText: 'Selling Price (${prefs.currencySymbol}) *',
                      ),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: FormBuilderValidators.compose([
                        FormBuilderValidators.required(),
                        FormBuilderValidators.numeric(),
                        FormBuilderValidators.min(0.01),
                      ]),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: FormBuilderTextField(
                      name: 'quantity',
                      decoration: const InputDecoration(
                        labelText: 'Quantity on Hand *',
                      ),
                      keyboardType: TextInputType.number,
                      validator: FormBuilderValidators.compose([
                        FormBuilderValidators.required(),
                        FormBuilderValidators.integer(),
                        FormBuilderValidators.min(0),
                      ]),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FormBuilderTextField(
                      name: 'reorderThreshold',
                      decoration: const InputDecoration(
                        labelText: 'Reorder Threshold *',
                      ),
                      keyboardType: TextInputType.number,
                      validator: FormBuilderValidators.compose([
                        FormBuilderValidators.required(),
                        FormBuilderValidators.integer(),
                        FormBuilderValidators.min(0),
                      ]),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              FormBuilderTextField(
                name: 'supplier',
                decoration: const InputDecoration(
                  labelText: 'Supplier (optional)',
                ),
              ),
              const SizedBox(height: 14),
              FormBuilderTextField(
                name: 'imageUrl',
                decoration: const InputDecoration(
                  labelText: 'Thumbnail Image URL (optional)',
                  hintText: 'https://...',
                ),
                keyboardType: TextInputType.url,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isSaving ? null : () => _submit(existing),
                child: _isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(_isEditing ? 'Save Changes' : 'Create Product'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submit(dynamic existing) async {
    if (!(_formKey.currentState?.saveAndValidate() ?? false)) {
      return;
    }

    final values = _formKey.currentState!.value;
    setState(() => _isSaving = true);

    try {
      final sku = values['sku'] as String;
      final name = values['name'] as String;
      final category = values['category'] as String;
      final costPrice = double.parse(values['costPrice'] as String);
      final sellingPrice = double.parse(values['sellingPrice'] as String);
      final quantity = int.parse(values['quantity'] as String);
      final reorderThreshold = int.parse(values['reorderThreshold'] as String);
      final supplier = values['supplier'] as String?;
      final imageUrl = values['imageUrl'] as String?;

      final notifier = ref.read(inventoryProvider.notifier);

      if (_isEditing && existing != null) {
        await notifier.updateProduct(
          existing.copyWith(
            sku: sku,
            name: name,
            category: category,
            costPrice: costPrice,
            sellingPrice: sellingPrice,
            quantity: quantity,
            reorderThreshold: reorderThreshold,
            supplier: supplier?.trim().isEmpty == true ? null : supplier?.trim(),
            imageUrl: imageUrl?.trim().isEmpty == true ? null : imageUrl?.trim(),
          ),
        );
      } else {
        await notifier.addProduct(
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
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEditing ? 'Product updated.' : 'Product added to inventory.',
            ),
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
        setState(() => _isSaving = false);
      }
    }
  }
}
