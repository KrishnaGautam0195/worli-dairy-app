import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/admin_product_model.dart';
import 'dummy_admin_products.dart';

/// Synchronous local repository contract retained for existing Admin UI tests.
abstract class AdminProductRepository {
  List<AdminProductModel> loadProducts({String search = ''});
  AdminProductModel addProduct(AdminProductModel product);
  AdminProductModel updateProduct(AdminProductModel product);
  AdminProductModel setProductActive({
    required String productId,
    required bool isActive,
  });
}

/// Asynchronous contract used by the Supabase-backed Admin UI.
abstract class AsyncAdminProductRepository {
  Future<List<AdminProductModel>> loadProducts({String search = ''});
  Future<AdminProductModel> addProduct(AdminProductModel product);
  Future<AdminProductModel> updateProduct(AdminProductModel product);
  Future<AdminProductModel> setProductActive({
    required String productId,
    required bool isActive,
  });
}

/// Local-only repository retained for previews and existing widget tests.
class LocalAdminProductRepository implements AdminProductRepository {
  LocalAdminProductRepository({List<AdminProductModel>? initialProducts})
    : _items = List<AdminProductModel>.from(
        initialProducts ?? DummyAdminProducts.initialProducts,
      );

  final List<AdminProductModel> _items;

  @override
  List<AdminProductModel> loadProducts({String search = ''}) {
    final query = search.trim().toLowerCase();
    return List<AdminProductModel>.unmodifiable(
      _items.where((item) => query.isEmpty || item.name.toLowerCase().contains(query)),
    );
  }

  @override
  AdminProductModel addProduct(AdminProductModel product) {
    _items.insert(0, product);
    return product;
  }

  @override
  AdminProductModel updateProduct(AdminProductModel product) {
    final index = _items.indexWhere((item) => item.id == product.id);
    if (index == -1) throw StateError('Product not found: ${product.id}');
    _items[index] = product;
    return product;
  }

  @override
  AdminProductModel setProductActive({
    required String productId,
    required bool isActive,
  }) {
    final index = _items.indexWhere((item) => item.id == productId);
    if (index == -1) throw StateError('Product not found: $productId');
    final updated = _items[index].copyWith(
      isActive: isActive,
      lastUpdated: 'Just now',
    );
    _items[index] = updated;
    return updated;
  }
}

/// Supabase implementation using the database's Admin-only RPC boundary.
/// The database remains the authority for checking the authenticated Admin role.
class SupabaseAdminProductRepository implements AsyncAdminProductRepository {
  SupabaseAdminProductRepository({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  static AdminProductImagePreset _presetFor(String name, String category) {
    final value = '${name.toLowerCase()} ${category.toLowerCase()}';
    if (value.contains('paneer')) return AdminProductImagePreset.paneerBlock;
    if (value.contains('curd') || value.contains('yogurt')) {
      return AdminProductImagePreset.curdBowl;
    }
    if (value.contains('buttermilk')) return AdminProductImagePreset.buttermilkGlass;
    if (value.contains('ghee')) return AdminProductImagePreset.gheeJar;
    if (value.contains('buffalo')) return AdminProductImagePreset.buffaloMilk;
    return AdminProductImagePreset.milkBottle;
  }

  AdminProductModel _fromJson(Map<String, dynamic> json) {
    final name = (json['product_name'] ?? '').toString();
    final category = (json['category'] ?? 'Other Dairy Products').toString();
    final price = json['price_inr'] ?? ((json['price_paise'] ?? 0) / 100);
    final updatedAt = DateTime.tryParse((json['updated_at'] ?? '').toString());
    return AdminProductModel(
      id: json['id'].toString(),
      name: name,
      description: (json['description'] ?? '').toString(),
      category: category,
      unit: (json['unit'] ?? '').toString(),
      priceInr: (price as num).toDouble(),
      imagePreset: _presetFor(name, category),
      isActive: json['is_active'] == true,
      lastUpdated: updatedAt == null
          ? 'Recently'
          : '${updatedAt.day.toString().padLeft(2, '0')}/${updatedAt.month.toString().padLeft(2, '0')}/${updatedAt.year}',
      imageUrl: json['image_url']?.toString(),
    );
  }

  Map<String, dynamic> _payload(AdminProductModel product) => {
    'p_product_name': product.name.trim(),
    'p_description': product.description.trim(),
    'p_category': product.category,
    'p_unit': product.unit,
    'p_price_inr': product.priceInr,
    'p_image_url': product.imageUrl,
  };

  void _requireAdminSession() {
    if (_client.auth.currentUser == null) {
      throw const AdminProductRepositoryException(
        'Sign in with an authorized Admin account to manage products.',
      );
    }
  }

  @override
  Future<List<AdminProductModel>> loadProducts({String search = ''}) async {
    _requireAdminSession();
    final result = await _client.rpc('admin_list_products', params: {
      'p_search': search.trim().isEmpty ? null : search.trim(),
      'p_limit': 100,
      'p_offset': 0,
    });
    final response = Map<String, dynamic>.from(result as Map);
    final rows = (response['products'] as List<dynamic>? ?? const []);
    return rows
        .map((row) => _fromJson(Map<String, dynamic>.from(row as Map)))
        .toList(growable: false);
  }

  @override
  Future<AdminProductModel> addProduct(AdminProductModel product) async {
    _requireAdminSession();
    final result = await _client.rpc('admin_create_product', params: {
      ..._payload(product),
      'p_is_active': product.isActive,
    });
    return _fromJson(Map<String, dynamic>.from(result as Map));
  }

  @override
  Future<AdminProductModel> updateProduct(AdminProductModel product) async {
    _requireAdminSession();
    final result = await _client.rpc('admin_update_product', params: {
      'p_product_id': product.id,
      ..._payload(product),
    });
    var updated = _fromJson(Map<String, dynamic>.from(result as Map));
    if (updated.isActive != product.isActive) {
      final statusResult = await _client.rpc('admin_set_product_active', params: {
        'p_product_id': product.id,
        'p_is_active': product.isActive,
      });
      final status = Map<String, dynamic>.from(statusResult as Map);
      updated = updated.copyWith(isActive: status['is_active'] == true);
    }
    return updated;
  }

  @override
  Future<AdminProductModel> setProductActive({
    required String productId,
    required bool isActive,
  }) async {
    _requireAdminSession();
    await _client.rpc('admin_set_product_active', params: {
      'p_product_id': productId,
      'p_is_active': isActive,
    });
    final products = await loadProducts();
    return products.firstWhere((product) => product.id == productId);
  }
}

class AdminProductRepositoryException implements Exception {
  const AdminProductRepositoryException(this.message);
  final String message;

  @override
  String toString() => message;
}
