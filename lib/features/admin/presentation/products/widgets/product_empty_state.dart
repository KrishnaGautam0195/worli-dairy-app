import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/font_sizes.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../../../core/widgets/base_text.dart';

/// Empty state card displayed when search or filters return zero products.
class ProductEmptyState extends StatelessWidget {
  const ProductEmptyState({
    super.key,
    required this.hasActiveFilters,
    required this.onResetFilters,
    required this.onAddProduct,
  });

  final bool hasActiveFilters;
  final VoidCallback onResetFilters;
  final VoidCallback onAddProduct;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(
              Icons.inventory_2_outlined,
              size: 32,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 14),
          BaseText(
            value: hasActiveFilters
                ? 'No matching products found'
                : 'No products in catalogue yet',
            showTranslation: false,
            textAlign: TextAlign.center,
            style: boldTextStyle(
              fontSize: fontSize17,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: BaseText(
              value: hasActiveFilters
                  ? 'Try adjusting the search text, category filter, or status filter to view products.'
                  : 'Create your first dairy product to manage units, pricing, and availability.',
              showTranslation: false,
              textAlign: TextAlign.center,
              style: regularTextStyle(
                fontSize: fontSize13,
                color: AppColors.textSecondary,
                height: 1.45,
              ),
            ),
          ),
          const SizedBox(height: 18),
          if (hasActiveFilters)
            OutlinedButton.icon(
              key: const Key('admin_product_reset_filters_button'),
              onPressed: onResetFilters,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
                minimumSize: const Size(0, 42),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: BaseText(
                value: 'Reset Filters',
                showTranslation: false,
                style: semiBoldTextStyle(
                  fontSize: fontSize13,
                  color: AppColors.primary,
                ),
              ),
            )
          else
            AppButton(
              key: const Key('admin_empty_add_product_button'),
              text: 'Add Product',
              leadingIcon: const Icon(
                Icons.add_rounded,
                size: 18,
                color: AppColors.surface,
              ),
              onPressed: onAddProduct,
              height: 42,
              borderRadius: 12,
              padding: const EdgeInsets.symmetric(horizontal: 20),
            ),
        ],
      ),
    );
  }
}
