import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/base_view/base_view.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/font_sizes.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../../../core/widgets/app_text_fields.dart';
import '../../../../../core/widgets/base_text.dart';
import '../../widgets/product_catalog_card.dart';
import '../../widgets/product_category_selector.dart';
import 'products_controller.dart';

class ConsumerProductsScreen extends BaseView<ConsumerProductsController> {
  ConsumerProductsScreen({super.key});

  @override
  Color pageBackgroundColor() => AppColors.background;

  @override
  Widget body(BuildContext context) {
    return Column(
      children: [
        _buildHeader(),
        const SizedBox(height: 14),
        Obx(
          () => ProductCategorySelector(
            categories: controller.categories,
            selectedCategory: controller.selectedCategory.value,
            onSelected: controller.selectCategory,
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: Obx(() {
            if (controller.isLoading.value && controller.products.isEmpty) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              );
            }

            if (controller.errorMessage.value != null &&
                controller.products.isEmpty) {
              return _buildErrorState(controller.errorMessage.value!);
            }

            final items = controller.filteredProducts;
            if (items.isEmpty) {
              return _buildEmptyState();
            }

            return RefreshIndicator(
              color: AppColors.primary,
              onRefresh: controller.loadProducts,
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                itemCount: items.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final product = items[index];
                  return Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: ProductCatalogCard(
                        product: product,
                        onViewDetails: () =>
                            controller.openProductDetails(product),
                      ),
                    ),
                  );
                },
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  BaseText(
                    value: 'Our Products',
                    showTranslation: false,
                    style: boldTextStyle(
                      fontSize: fontSize20,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  BaseText(
                    value:
                        'Fresh dairy essentials, delivered to your doorstep.',
                    showTranslation: false,
                    style: regularTextStyle(
                      fontSize: fontSize13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Obx(() {
                    final hasQuery = controller.searchQuery.value
                        .trim()
                        .isNotEmpty;
                    return AppTextField(
                      key: const Key('products_search_field'),
                      controller: controller.searchController,
                      hintText: 'Search products by name...',
                      keyboardType: TextInputType.text,
                      textInputAction: TextInputAction.search,
                      filled: true,
                      fillColor: AppColors.background,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      onChanged: controller.onSearchChanged,
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: AppColors.textSecondary,
                        size: 20,
                      ),
                      suffixIcon: hasQuery
                          ? IconButton(
                              key: const Key('products_clear_search_button'),
                              onPressed: controller.clearSearch,
                              icon: const Icon(
                                Icons.close_rounded,
                                color: AppColors.textSecondary,
                                size: 20,
                              ),
                            )
                          : null,
                    );
                  }),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(maxWidth: 420),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cloud_off_rounded,
                size: 36,
                color: AppColors.error,
              ),
              const SizedBox(height: 12),
              BaseText(
                value: 'Unable to Load Products',
                showTranslation: false,
                style: boldTextStyle(
                  fontSize: fontSize17,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              BaseText(
                value: message,
                showTranslation: false,
                textAlign: TextAlign.center,
                style: regularTextStyle(
                  fontSize: fontSize13,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              AppButton(
                key: const Key('products_retry_button'),
                text: 'Retry',
                height: 42,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                borderRadius: 12,
                backgroundColor: AppColors.primary,
                textColor: AppColors.surface,
                onPressed: controller.loadProducts,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    final hasActiveFilter = controller.products.isNotEmpty;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(maxWidth: 420),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 58,
                width: 58,
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Icon(
                  Icons.search_off_rounded,
                  size: 28,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 14),
              BaseText(
                value: 'No products found',
                showTranslation: false,
                textAlign: TextAlign.center,
                style: boldTextStyle(
                  fontSize: fontSize17,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              BaseText(
                value: hasActiveFilter
                    ? 'Try clearing your search or switching to All categories.'
                    : 'No active dairy products are currently listed.',
                showTranslation: false,
                textAlign: TextAlign.center,
                style: regularTextStyle(
                  fontSize: fontSize13,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              AppButton(
                key: const Key('products_reset_filters_button'),
                text: hasActiveFilter ? 'Reset Filters' : 'Refresh',
                height: 42,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                borderRadius: 12,
                backgroundColor: AppColors.primary,
                textColor: AppColors.surface,
                onPressed: hasActiveFilter
                    ? controller.resetFilters
                    : controller.loadProducts,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
