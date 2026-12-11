import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/font_sizes.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../../../core/widgets/base_text.dart';
import '../models/admin_product_model.dart';
import 'product_image_preview.dart';
import 'product_status_badge.dart';

/// Responsive product card for tablet and mobile browser screens.
class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    required this.onView,
    required this.onEdit,
    required this.onToggleAvailability,
  });

  final AdminProductModel product;
  final VoidCallback onView;
  final VoidCallback onEdit;
  final VoidCallback onToggleAvailability;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: Key('admin_product_card_${product.id}'),
      onTap: onView,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: product.isActive
              ? AppColors.surface
              : AppColors.background.withValues(alpha: 0.8),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: product.isActive
                ? AppColors.border
                : AppColors.error.withValues(alpha: 0.25),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ProductImagePreview(preset: product.imagePreset, size: 50),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: BaseText(
                              value: product.name,
                              showTranslation: false,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: boldTextStyle(
                                fontSize: fontSize15,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ProductStatusBadge(isActive: product.isActive),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.background,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: BaseText(
                              value: product.category,
                              showTranslation: false,
                              style: mediumTextStyle(
                                fontSize: fontSize11,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          BaseText(
                            value: '• ${product.unit}',
                            showTranslation: false,
                            style: mediumTextStyle(
                              fontSize: fontSize12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (product.description.trim().isNotEmpty) ...[
              const SizedBox(height: 10),
              BaseText(
                value: product.description,
                showTranslation: false,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: regularTextStyle(
                  fontSize: fontSize12,
                  color: AppColors.textSecondary,
                  height: 1.4,
                ),
              ),
            ],
            const SizedBox(height: 12),
            const Divider(height: 1, color: AppColors.border),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BaseText(
                      value: product.formattedPrice,
                      showTranslation: false,
                      style: boldTextStyle(
                        fontSize: fontSize18,
                        color: AppColors.primary,
                      ),
                    ),
                    BaseText(
                      value: 'Updated ${product.lastUpdated}',
                      showTranslation: false,
                      style: regularTextStyle(
                        fontSize: fontSize11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    OutlinedButton.icon(
                      key: Key('admin_product_card_view_${product.id}'),
                      onPressed: onView,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textPrimary,
                        side: const BorderSide(color: AppColors.border),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                      ),
                      icon: const Icon(Icons.visibility_outlined, size: 16),
                      label: BaseText(
                        value: 'Details',
                        showTranslation: false,
                        style: semiBoldTextStyle(
                          fontSize: fontSize12,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      key: Key('admin_product_card_edit_${product.id}'),
                      onPressed: onEdit,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(color: AppColors.primary),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                      ),
                      icon: const Icon(Icons.edit_outlined, size: 16),
                      label: BaseText(
                        value: 'Edit',
                        showTranslation: false,
                        style: semiBoldTextStyle(
                          fontSize: fontSize12,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Switch.adaptive(
                      key: Key('admin_product_card_toggle_${product.id}'),
                      value: product.isActive,
                      activeThumbColor: AppColors.surface,
                      activeTrackColor: AppColors.primary,
                      onChanged: (_) => onToggleAvailability(),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
