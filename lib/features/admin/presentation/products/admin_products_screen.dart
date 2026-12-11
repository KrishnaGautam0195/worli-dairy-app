import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/base_text.dart';
import '../../admin_navigation/admin_layout.dart';
import '../../models/admin_dashboard_models.dart';
import '../widgets/admin_dashboard_widgets.dart';
import 'admin_add_product_screen.dart';
import 'admin_edit_product_screen.dart';
import 'data/admin_product_repository.dart';
import 'models/admin_product_model.dart';
import 'widgets/product_card.dart';
import 'widgets/product_details_dialog.dart';
import 'widgets/product_empty_state.dart';
import 'widgets/product_filter_bar.dart';
import 'widgets/product_table.dart';

/// Admin Product Management screen supporting search, filters, sorting, and CRUD in local UI state.
class AdminProductsScreen extends StatefulWidget {
  const AdminProductsScreen({super.key, this.repository});

  final AdminProductRepository? repository;

  @override
  State<AdminProductsScreen> createState() => _AdminProductsScreenState();
}

class _AdminProductsScreenState extends State<AdminProductsScreen> {
  final TextEditingController _searchController = TextEditingController();

  late final Object _repository =
      widget.repository ?? SupabaseAdminProductRepository();

  Future<List<AdminProductModel>> _fetchProducts() {
    final repository = _repository;
    if (repository is AsyncAdminProductRepository) {
      return repository.loadProducts();
    }
    return Future.value((repository as AdminProductRepository).loadProducts());
  }

  Future<void> _createProduct(AdminProductModel product) async {
    final repository = _repository;
    if (repository is AsyncAdminProductRepository) {
      await repository.addProduct(product);
    } else {
      (repository as AdminProductRepository).addProduct(product);
    }
  }

  Future<void> _saveProduct(AdminProductModel product) async {
    final repository = _repository;
    if (repository is AsyncAdminProductRepository) {
      await repository.updateProduct(product);
    } else {
      (repository as AdminProductRepository).updateProduct(product);
    }
  }

  Future<void> _changeProductStatus(String id, bool active) async {
    final repository = _repository;
    if (repository is AsyncAdminProductRepository) {
      await repository.setProductActive(productId: id, isActive: active);
    } else {
      (repository as AdminProductRepository)
          .setProductActive(productId: id, isActive: active);
    }
  }
  List<AdminProductModel> _products = [];
  bool _isLoading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    setState(() { _isLoading = true; _loadError = null; });
    try {
      final products = await _fetchProducts();
      if (!mounted) return;
      setState(() { _products = products; _isLoading = false; });
    } catch (error) {
      if (!mounted) return;
      setState(() { _loadError = error.toString(); _isLoading = false; });
    }
  }

  String _searchQuery = '';
  String? _selectedCategory;
  AdminProductStatusFilter _statusFilter = AdminProductStatusFilter.all;
  AdminProductSortOption _sortOption = AdminProductSortOption.nameAsc;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<String> get _availableCategories {
    final ordered = <String>{
      ...kAdminProductCategories,
      ..._products.map((product) => product.category),
    };
    return ordered.toList();
  }

  bool get _hasActiveFilters =>
      _searchQuery.trim().isNotEmpty ||
      _selectedCategory != null ||
      _statusFilter != AdminProductStatusFilter.all;

  List<AdminProductModel> get _filteredProducts {
    final normalizedQuery = _searchQuery.trim().toLowerCase();

    final filtered = _products.where((product) {
      if (normalizedQuery.isNotEmpty &&
          !product.name.toLowerCase().contains(normalizedQuery)) {
        return false;
      }
      if (_selectedCategory != null && product.category != _selectedCategory) {
        return false;
      }
      if (_statusFilter == AdminProductStatusFilter.active &&
          !product.isActive) {
        return false;
      }
      if (_statusFilter == AdminProductStatusFilter.inactive &&
          product.isActive) {
        return false;
      }
      return true;
    }).toList();

    filtered.sort((a, b) {
      switch (_sortOption) {
        case AdminProductSortOption.nameAsc:
          return a.name.toLowerCase().compareTo(b.name.toLowerCase());
        case AdminProductSortOption.nameDesc:
          return b.name.toLowerCase().compareTo(a.name.toLowerCase());
        case AdminProductSortOption.priceAsc:
          return a.priceInr.compareTo(b.priceInr);
        case AdminProductSortOption.priceDesc:
          return b.priceInr.compareTo(a.priceInr);
      }
    });

    return filtered;
  }

  List<AdminSummaryMetric> get _summaryMetrics {
    final totalCount = _products.length;
    final activeCount = _products.where((p) => p.isActive).length;
    final inactiveCount = totalCount - activeCount;
    final categoryCount = _products.map((p) => p.category).toSet().length;

    return [
      AdminSummaryMetric(
        label: 'Total Products',
        value: '$totalCount',
        icon: Icons.inventory_2_rounded,
        accentColor: AppColors.primary,
        subtitle: 'Dairy catalogue SKUs',
      ),
      AdminSummaryMetric(
        label: 'Active Products',
        value: '$activeCount',
        icon: Icons.check_circle_rounded,
        accentColor: AppColors.delivered,
        subtitle: 'Available for orders',
      ),
      AdminSummaryMetric(
        label: 'Inactive Products',
        value: '$inactiveCount',
        icon: Icons.pause_circle_rounded,
        accentColor: AppColors.error,
        subtitle: 'Hidden from new orders',
      ),
      AdminSummaryMetric(
        label: 'Product Categories',
        value: '$categoryCount',
        icon: Icons.category_rounded,
        accentColor: AppColors.reward,
        subtitle: 'Active dairy groups',
      ),
    ];
  }

  void _showFeedbackMessage(String message, {bool isError = false}) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? AppColors.error : AppColors.primary,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
        ),
      );
  }

  void _resetFilters() {
    setState(() {
      _searchController.clear();
      _searchQuery = '';
      _selectedCategory = null;
      _statusFilter = AdminProductStatusFilter.all;
      _sortOption = AdminProductSortOption.nameAsc;
    });
  }

  Future<void> _openAddProduct() async {
    final created = await Navigator.of(context).push<AdminProductModel>(
      MaterialPageRoute<AdminProductModel>(
        builder: (_) => const AdminAddProductScreen(),
      ),
    );

    if (!mounted || created == null) return;
    try {
      await _createProduct(created);
      await _loadProducts();
      if (mounted) _showFeedbackMessage('${created.name} added to product list.');
    } catch (error) {
      _showFeedbackMessage(error.toString(), isError: true);
    }
  }

  Future<void> _openEditProduct(AdminProductModel product) async {
    final updated = await Navigator.of(context).push<AdminProductModel>(
      MaterialPageRoute<AdminProductModel>(
        builder: (_) => AdminEditProductScreen(product: product),
      ),
    );

    if (!mounted || updated == null) return;
    final index = _products.indexWhere((item) => item.id == updated.id);
    if (index == -1) {
      _showFeedbackMessage(
        'Could not locate product to update.',
        isError: true,
      );
      return;
    }

    try {
      await _saveProduct(updated);
      await _loadProducts();
      if (mounted) _showFeedbackMessage('${updated.name} updated successfully.');
    } catch (error) {
      _showFeedbackMessage(error.toString(), isError: true);
    }
  }

  void _openProductDetails(AdminProductModel product) {
    showDialog<void>(
      context: context,
      builder: (_) => ProductDetailsDialog(
        product: product,
        onEdit: () => _openEditProduct(product),
        onToggleAvailability: () => _confirmToggleAvailability(product),
      ),
    );
  }

  Future<void> _confirmToggleAvailability(AdminProductModel product) async {
    final willActivate = !product.isActive;
    final actionLabel = willActivate ? 'Activate' : 'Deactivate';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: const Key('admin_product_status_confirm_dialog'),
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: BaseText(
          value: '$actionLabel Product',
          showTranslation: false,
          style: boldTextStyle(
            fontSize: fontSize18,
            color: AppColors.textPrimary,
          ),
        ),
        content: BaseText(
          value: willActivate
              ? 'Mark "${product.name}" as Active? It will be available for the product catalogue.'
              : 'Mark "${product.name}" as Inactive? It will not be available for new orders.',
          showTranslation: false,
          style: regularTextStyle(
            fontSize: fontSize13,
            color: AppColors.textSecondary,
            height: 1.45,
          ),
        ),
        actions: [
          TextButton(
            key: const Key('admin_product_status_cancel_button'),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: BaseText(
              value: 'Cancel',
              showTranslation: false,
              style: mediumTextStyle(
                fontSize: fontSize13,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          AppButton(
            key: const Key('admin_product_status_confirm_button'),
            text: actionLabel,
            width: 120,
            height: 40,
            borderRadius: 12,
            backgroundColor: willActivate ? AppColors.primary : AppColors.error,
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;
    final index = _products.indexWhere((item) => item.id == product.id);
    if (index == -1) return;

    try {
      await _changeProductStatus(product.id, willActivate);
      await _loadProducts();
      if (mounted) _showFeedbackMessage(
        '${product.name} marked as ${willActivate ? 'Active' : 'Inactive'}.',
      );
    } catch (error) {
      _showFeedbackMessage(error.toString(), isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final visibleProducts = _filteredProducts;

    return AdminLayout(
      activeSection: AdminNavSection.products,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final isDesktop = width >= 960;
          final isMobile = width < 640;

          return SingleChildScrollView(
            padding: EdgeInsets.all(isMobile ? 16 : 24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1320),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildPageHeader(isMobile: isMobile),
                    const SizedBox(height: 18),
                    AdminSummaryMetricsGrid(
                      metrics: _summaryMetrics,
                      isMobile: isMobile,
                      isDesktop: isDesktop,
                    ),
                    const SizedBox(height: 18),
                    ProductFilterBar(
                      searchController: _searchController,
                      searchQuery: _searchQuery,
                      selectedCategory: _selectedCategory,
                      statusFilter: _statusFilter,
                      sortOption: _sortOption,
                      availableCategories: _availableCategories,
                      visibleCount: visibleProducts.length,
                      totalCount: _products.length,
                      onSearchChanged: (value) {
                        setState(() => _searchQuery = value);
                      },
                      onClearSearch: () {
                        setState(() {
                          _searchController.clear();
                          _searchQuery = '';
                        });
                      },
                      onCategoryChanged: (value) {
                        setState(() => _selectedCategory = value);
                      },
                      onStatusFilterChanged: (value) {
                        setState(() => _statusFilter = value);
                      },
                      onSortChanged: (value) {
                        setState(() => _sortOption = value);
                      },
                      onResetAll: _resetFilters,
                    ),
                    const SizedBox(height: 18),
                    if (_isLoading)
                      const Padding(
                        padding: EdgeInsets.all(48),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (_loadError != null)
                      _buildLoadError()
                    else if (visibleProducts.isEmpty)
                      ProductEmptyState(
                        hasActiveFilters: _hasActiveFilters,
                        onResetFilters: _resetFilters,
                        onAddProduct: _openAddProduct,
                      )
                    else if (isDesktop)
                      ProductTable(
                        products: visibleProducts,
                        onViewProduct: _openProductDetails,
                        onEditProduct: _openEditProduct,
                        onToggleAvailability: _confirmToggleAvailability,
                      )
                    else
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: visibleProducts
                            .map(
                              (product) => Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: ProductCard(
                                  product: product,
                                  onView: () => _openProductDetails(product),
                                  onEdit: () => _openEditProduct(product),
                                  onToggleAvailability: () =>
                                      _confirmToggleAvailability(product),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLoadError() => Container(
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      children: [
        const Icon(Icons.lock_outline_rounded, size: 32, color: AppColors.error),
        const SizedBox(height: 12),
        Text('Unable to load products', style: boldTextStyle(fontSize: fontSize18, color: AppColors.textPrimary)),
        const SizedBox(height: 8),
        Text(_loadError ?? 'Please try again.', textAlign: TextAlign.center, style: regularTextStyle(fontSize: fontSize13, color: AppColors.textSecondary)),
        const SizedBox(height: 16),
        AppButton(text: 'Retry', onPressed: _loadProducts, height: 42, width: 120),
      ],
    ),
  );

  Widget _buildPageHeader({required bool isMobile}) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Wrap(
        spacing: 16,
        runSpacing: 14,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BaseText(
                  value: 'Product Management',
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: isMobile ? fontSize20 : fontSize24,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                BaseText(
                  value:
                      'Manage dairy products, prices, units and availability.',
                  showTranslation: false,
                  style: regularTextStyle(
                    fontSize: fontSize13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          AppButton(
            key: const Key('admin_add_product_button'),
            text: 'Add Product',
            leadingIcon: const Icon(
              Icons.add_rounded,
              size: 18,
              color: AppColors.surface,
            ),
            onPressed: _openAddProduct,
            height: 44,
            borderRadius: 12,
            padding: const EdgeInsets.symmetric(horizontal: 18),
          ),
        ],
      ),
    );
  }
}
