import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sizer/sizer.dart';
import 'package:worli_dairy_app/app/app_router.dart';
import 'package:worli_dairy_app/core/routes/app_routes.dart';
import 'package:worli_dairy_app/core/services/shared_pref_service.dart';
import 'package:worli_dairy_app/core/theme/theme.dart';
import 'package:worli_dairy_app/features/admin/authentication/admin_auth_service.dart';
import 'package:worli_dairy_app/features/admin/presentation/products/admin_products_screen.dart';
import 'package:worli_dairy_app/features/admin/presentation/products/data/admin_product_repository.dart';
import 'package:worli_dairy_app/features/admin/presentation/products/models/admin_product_model.dart';
import 'package:worli_dairy_app/features/admin/presentation/products/widgets/product_card.dart';
import 'package:worli_dairy_app/features/admin/presentation/products/widgets/product_table.dart';
import 'package:worli_dairy_app/features/authentication/auth_session_service.dart';

Widget _buildAdminProductsApp({required Size size}) {
  return Sizer(
    builder: (_, _, _) => MediaQuery(
      data: MediaQueryData(size: size),
      child: GetMaterialApp(
        theme: AppTheme.lightTheme,
        initialRoute: AppRoutes.adminProducts,
        getPages: AppRouter.buildPages(isWebOverride: true),
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    Get.reset();
    SharedPreferences.setMockInitialValues({});
    await SharedPrefService.init();
    Get.put<AuthSessionService>(AuthSessionService(), permanent: true);
    final adminAuth = Get.put<AdminMockAuthService>(
      AdminMockAuthService(),
      permanent: true,
    );
    await adminAuth.login(
      email: AdminMockAuthService.demoEmail,
      password: AdminMockAuthService.demoPassword,
    );
  });

  tearDown(() {
    Get.reset();
  });

  group('LocalAdminProductRepository unit behavior', () {
    test('loads dummy products, adds, updates without duplicates, and toggles active status', () {
      final repo = LocalAdminProductRepository();
      final initial = repo.loadProducts();
      expect(initial.length, 8);
      expect(initial.where((p) => p.name == 'Cow Milk').first.priceInr, 30);

      const newProduct = AdminProductModel(
        id: 'prod_test_1',
        name: 'A2 Desi Ghee',
        description: 'Pure cultured ghee',
        category: 'Ghee',
        unit: '500 ml',
        priceInr: 450,
        imagePreset: AdminProductImagePreset.gheeJar,
        isActive: true,
        lastUpdated: 'Just now',
      );
      repo.addProduct(newProduct);
      expect(repo.loadProducts().length, 9);

      repo.updateProduct(newProduct.copyWith(priceInr: 475));
      expect(repo.loadProducts().length, 9);
      expect(
        repo.loadProducts().firstWhere((p) => p.id == 'prod_test_1').priceInr,
        475,
      );

      final toggled = repo.setProductActive(
        productId: 'prod_test_1',
        isActive: false,
      );
      expect(toggled.isActive, isFalse);
      expect(
        repo.loadProducts().firstWhere((p) => p.id == 'prod_test_1').isActive,
        isFalse,
      );
    });
  });

  group('Admin Module 2: Product Management UI & Responsive Verification', () {
    testWidgets(
      'desktop (1440x900) displays summary cards, table, search, filters, and sorting',
      (tester) async {
        tester.view.physicalSize = const Size(1440, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          _buildAdminProductsApp(size: const Size(1440, 900)),
        );
        await tester.pumpAndSettle();

        expect(find.byType(AdminProductsScreen), findsOneWidget);
        expect(find.byType(ProductTable), findsOneWidget);
        expect(find.byType(ProductCard), findsNothing);
        expect(find.text('Product Management'), findsOneWidget);
        expect(find.text('Total Products'), findsOneWidget);
        expect(find.text('Active Products'), findsOneWidget);
        expect(find.text('Inactive Products'), findsOneWidget);
        expect(find.text('Product Categories'), findsOneWidget);
        expect(find.text('Cow Milk'), findsOneWidget);
        expect(find.text('₹30'), findsOneWidget);

        // Search filter by name.
        await tester.enterText(
          find.byKey(const Key('admin_product_search_field')),
          'Paneer',
        );
        await tester.pumpAndSettle();
        expect(find.text('Showing 1 of 8 products'), findsOneWidget);
        expect(
          find.byKey(const Key('admin_product_row_prod_paneer_200')),
          findsOneWidget,
        );
        expect(find.text('Cow Milk'), findsNothing);

        // Clear filters resets all products.
        await tester.tap(find.byKey(const Key('admin_product_clear_filters')));
        await tester.pumpAndSettle();
        expect(find.text('Showing 8 of 8 products'), findsOneWidget);

        // Filter by Inactive status -> Toned Milk & Buttermilk.
        await tester.tap(
          find.byKey(const ValueKey('admin_product_status_filter_all')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Inactive').last);
        await tester.pumpAndSettle();
        expect(find.text('Showing 2 of 8 products'), findsOneWidget);
        expect(find.text('Toned Milk'), findsOneWidget);
        expect(
          find.byKey(const Key('admin_product_row_prod_buttermilk_500')),
          findsOneWidget,
        );

        // Reset and sort by Price High to Low -> Ghee first.
        await tester.tap(find.byKey(const Key('admin_product_clear_filters')));
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey('admin_product_sort_dropdown_nameAsc')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Price: High to Low').last);
        await tester.pumpAndSettle();

        final gY = tester
            .getTopLeft(
              find.byKey(const Key('admin_product_row_prod_ghee_500')),
            )
            .dy;
        final bY = tester
            .getTopLeft(
              find.byKey(const Key('admin_product_row_prod_buttermilk_500')),
            )
            .dy;
        expect(gY, lessThan(bY));
      },
    );

    testWidgets(
      'Add Product validates required fields and adds valid product updating summary cards',
      (tester) async {
        tester.view.physicalSize = const Size(1440, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          _buildAdminProductsApp(size: const Size(1440, 900)),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('admin_add_product_button')));
        await tester.pumpAndSettle();
        expect(find.text('Add Product'), findsWidgets);

        // Attempt empty submit -> validation errors block save.
        await tester.ensureVisible(
          find.byKey(const Key('admin_product_form_save_button')),
        );
        await tester.tap(
          find.byKey(const Key('admin_product_form_save_button')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Product name is required'), findsOneWidget);
        expect(find.text('Price is required'), findsOneWidget);
        expect(find.text('Category is required'), findsOneWidget);
        expect(find.text('Unit is required'), findsOneWidget);

        // Enter negative price -> rejected.
        await tester.enterText(
          find.byKey(const Key('admin_product_name_field')),
          'Malai Lassi',
        );
        await tester.enterText(
          find.byKey(const Key('admin_product_price_field')),
          '-15',
        );
        await tester.tap(find.byKey(const Key('admin_product_category_field')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Other Dairy Products').last);
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('admin_product_unit_field')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('250 ml').last);
        await tester.pumpAndSettle();

        await tester.ensureVisible(
          find.byKey(const Key('admin_product_form_save_button')),
        );
        await tester.tap(
          find.byKey(const Key('admin_product_form_save_button')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Enter a valid positive price'), findsOneWidget);

        // Fix price and save -> returns to list, adds item, updates summary cards.
        await tester.enterText(
          find.byKey(const Key('admin_product_price_field')),
          '45',
        );
        await tester.ensureVisible(
          find.byKey(const Key('admin_product_form_save_button')),
        );
        await tester.tap(
          find.byKey(const Key('admin_product_form_save_button')),
        );
        await tester.pumpAndSettle();

        expect(find.byType(AdminProductsScreen), findsOneWidget);
        expect(find.text('Showing 9 of 9 products'), findsOneWidget);
        expect(find.text('Malai Lassi'), findsOneWidget);
        expect(find.text('₹45'), findsOneWidget);
      },
    );

    testWidgets(
      'Product Details, Edit Product (no duplicate), and availability toggle confirmation work',
      (tester) async {
        tester.view.physicalSize = const Size(1440, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          _buildAdminProductsApp(size: const Size(1440, 900)),
        );
        await tester.pumpAndSettle();

        // Open Details for Cow Milk -> launch Edit Product from Details.
        await tester.ensureVisible(
          find.byKey(const Key('admin_product_view_prod_cow_milk_500')),
        );
        await tester.tap(
          find.byKey(const Key('admin_product_view_prod_cow_milk_500')),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const Key('admin_product_details_dialog')),
          findsOneWidget,
        );

        await tester.tap(
          find.byKey(const Key('admin_product_details_edit_button')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Edit Product'), findsOneWidget);

        // Update Cow Milk price from 30 -> 34 and save (no duplicate!).
        await tester.enterText(
          find.byKey(const Key('admin_product_price_field')),
          '34',
        );
        await tester.ensureVisible(
          find.byKey(const Key('admin_product_form_save_button')),
        );
        await tester.tap(
          find.byKey(const Key('admin_product_form_save_button')),
        );
        await tester.pumpAndSettle();

        expect(find.text('Showing 8 of 8 products'), findsOneWidget);
        expect(find.text('₹34'), findsOneWidget);

        // Toggle Cow Milk availability -> cancel first, then confirm.
        await tester.ensureVisible(
          find.byKey(const Key('admin_product_toggle_prod_cow_milk_500')),
        );
        await tester.tap(
          find.byKey(const Key('admin_product_toggle_prod_cow_milk_500')),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const Key('admin_product_status_confirm_dialog')),
          findsOneWidget,
        );
        await tester.tap(
          find.byKey(const Key('admin_product_status_cancel_button')),
        );
        await tester.pumpAndSettle();

        // Confirm deactivation -> summary Active/Inactive update (6->5, 2->3).
        await tester.tap(
          find.byKey(const Key('admin_product_toggle_prod_cow_milk_500')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const Key('admin_product_status_confirm_button')),
        );
        await tester.pumpAndSettle();

        expect(find.text('Cow Milk marked as Inactive.'), findsOneWidget);
        expect(find.text('5'), findsWidgets);
        expect(find.text('3'), findsWidgets);
        expect(
          tester
              .widget<Switch>(
                find.byKey(const Key('admin_product_toggle_prod_cow_milk_500')),
              )
              .value,
          isFalse,
        );
      },
    );

    testWidgets(
      'mobile browser (390x844) renders ProductCard layout and drawer without overflow',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          _buildAdminProductsApp(size: const Size(390, 844)),
        );
        await tester.pumpAndSettle();

        expect(find.byType(AdminProductsScreen), findsOneWidget);
        expect(find.byType(ProductCard), findsWidgets);
        expect(find.byType(ProductTable), findsNothing);
        expect(find.text('Product Management'), findsOneWidget);
      },
    );
  });
}
