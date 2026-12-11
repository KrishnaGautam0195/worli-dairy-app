import '../models/admin_product_model.dart';
import 'dummy_admin_products.dart';

/// Contract for Admin Product Management CRUD operations.
///
/// Future Supabase integration can implement this interface backed by
/// `admin_list_products`, `admin_create_product`, `admin_update_product`,
/// and `admin_set_product_active` RPCs without modifying Admin UI widgets.
abstract class AdminProductRepository {
  List<AdminProductModel> loadProducts();
  AdminProductModel addProduct(AdminProductModel product);
  AdminProductModel updateProduct(AdminProductModel product);
  AdminProductModel setProductActive({
    required String productId,
    required bool isActive,
  });
}

/// Static-phase in-memory implementation seeded from [DummyAdminProducts].
class LocalAdminProductRepository implements AdminProductRepository {
  LocalAdminProductRepository({List<AdminProductModel>? initialProducts})
    : _items = List<AdminProductModel>.from(
        initialProducts ?? DummyAdminProducts.initialProducts,
      );

  final List<AdminProductModel> _items;

  @override
  List<AdminProductModel> loadProducts() =>
      List<AdminProductModel>.unmodifiable(_items);

  @override
  AdminProductModel addProduct(AdminProductModel product) {
    _items.insert(0, product);
    return product;
  }

  @override
  AdminProductModel updateProduct(AdminProductModel product) {
    final index = _items.indexWhere((item) => item.id == product.id);
    if (index == -1) {
      throw StateError('Product not found: ${product.id}');
    }
    _items[index] = product;
    return product;
  }

  @override
  AdminProductModel setProductActive({
    required String productId,
    required bool isActive,
  }) {
    final index = _items.indexWhere((item) => item.id == productId);
    if (index == -1) {
      throw StateError('Product not found: $productId');
    }
    final updated = _items[index].copyWith(
      isActive: isActive,
      lastUpdated: 'Just now',
    );
    _items[index] = updated;
    return updated;
  }
}
