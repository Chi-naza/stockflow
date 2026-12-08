import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stockflow/app/app.dart';
import 'package:stockflow/data/datasources/local_storage_service.dart';
import 'package:stockflow/models/product.dart';
import 'package:stockflow/providers/repository_providers.dart';

void main() {
  Future<Widget> buildTestApp({List<Product>? products}) async {
    SharedPreferences.setMockInitialValues({
      'pref_business_name': 'Corner Goods',
    });
    final prefs = await SharedPreferences.getInstance();
    final storage = InMemoryLocalStorageService(
      initialProducts: products ??
          const [
            Product(
              id: 'p1',
              sku: 'CF-01',
              name: 'Artisan Espresso',
              category: 'Beverages',
              costPrice: 7.0,
              sellingPrice: 15.0,
              quantity: 20,
              reorderThreshold: 5,
            ),
            Product(
              id: 'p2',
              sku: 'BK-01',
              name: 'Butter Croissant',
              category: 'Bakery',
              costPrice: 2.0,
              sellingPrice: 5.5,
              quantity: 3,
              reorderThreshold: 5,
            ),
          ],
    );

    return ProviderScope(
      overrides: [
        localStorageServiceProvider.overrideWithValue(storage),
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const StockFlowApp(),
    );
  }

  testWidgets('renders dashboard KPIs and navigates to inventory search', (
    tester,
  ) async {
    await tester.pumpWidget(await buildTestApp());
    await tester.pumpAndSettle();

    expect(find.text('Corner Goods'), findsOneWidget);
    expect(find.text('Inventory Value'), findsOneWidget);
    expect(find.text('Attention Needed'), findsOneWidget);

    await tester.tap(find.text('Inventory'));
    await tester.pumpAndSettle();

    expect(find.text('Artisan Espresso'), findsOneWidget);
    expect(find.text('Butter Croissant'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Croissant');
    await tester.pumpAndSettle();

    expect(find.text('Butter Croissant'), findsOneWidget);
    expect(find.text('Artisan Espresso'), findsNothing);
  });

  testWidgets('adds a new product and edits an existing product via forms', (
    tester,
  ) async {
    await tester.pumpWidget(await buildTestApp());
    await tester.pumpAndSettle();

    // Navigate to Inventory tab and tap Add Product FAB
    await tester.tap(find.text('Inventory'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add Product'));
    await tester.pumpAndSettle();

    expect(find.text('Create Product'), findsOneWidget);

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'TEA-100');
    await tester.enterText(fields.at(1), 'Jasmine Green Tea');
    await tester.enterText(fields.at(2), '4.00');
    await tester.enterText(fields.at(3), '11.50');
    await tester.enterText(fields.at(4), '30');
    await tester.enterText(fields.at(5), '8');

    await tester.ensureVisible(find.text('Create Product'));
    await tester.tap(find.text('Create Product'));
    await tester.pumpAndSettle();

    // Filter down to the newly created product so it sits clearly at the top
    await tester.enterText(find.byType(TextField), 'Jasmine');
    await tester.pumpAndSettle();
    expect(find.text('Jasmine Green Tea'), findsOneWidget);

    // Open product detail and edit
    await tester.tap(find.text('Jasmine Green Tea'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();

    expect(find.text('Save Changes'), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(1), 'Organic Jasmine Tea');
    await tester.ensureVisible(find.text('Save Changes'));
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();

    expect(find.text('Organic Jasmine Tea'), findsOneWidget);
  });

  testWidgets('records a sale and updates product inventory quantity', (
    tester,
  ) async {
    await tester.pumpWidget(await buildTestApp());
    await tester.pumpAndSettle();

    // Start recording a sale from Dashboard
    await tester.ensureVisible(find.text('Record Sale'));
    await tester.tap(find.text('Record Sale'));
    await tester.pumpAndSettle();

    expect(find.text('Artisan Espresso'), findsOneWidget);
    expect(find.textContaining('20 available'), findsOneWidget);

    // Tap '+' on Artisan Espresso twice (2 units)
    final addButtons = find.byIcon(Icons.add_circle_outline);
    await tester.tap(addButtons.first);
    await tester.pump();
    await tester.tap(addButtons.first);
    await tester.pump();

    await tester.tap(find.text('Complete Sale'));
    await tester.pumpAndSettle();

    // Verify quantity decreased from 20 to 18 in Inventory
    await tester.tap(find.text('Inventory'));
    await tester.pumpAndSettle();
    expect(find.text('In Stock (18)'), findsOneWidget);

    // Verify sale appears in Sales History
    await tester.tap(find.text('Sales'));
    await tester.pumpAndSettle();
    expect(find.text('1 Transactions'), findsOneWidget);
  });

  testWidgets('displays analytics charts and business settings screen', (
    tester,
  ) async {
    await tester.pumpWidget(await buildTestApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Analytics'));
    await tester.pumpAndSettle();
    expect(find.text('7-Day Sales Revenue'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Inventory Value by Category'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Inventory Value by Category'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Store Profile & Defaults'), findsOneWidget);
    expect(find.text('Save Preferences'), findsOneWidget);
  });
}
