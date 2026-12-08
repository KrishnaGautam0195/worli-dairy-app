import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/font_sizes.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../../../core/widgets/base_text.dart';
import '../models/admin_product_model.dart';
import 'product_image_preview.dart';
import 'product_status_badge.dart';

/// Clean detail dialog showing full product metadata and Edit / Toggle actions.
class ProductDetailsDialog extends StatelessWidget {
  const ProductDetailsDialog({
    super.key,
    required this.product,
    required this.onEdit,
    required this.onToggleAvailability,
  });

  final AdminProductModel product;
  final VoidCallback onEdit;
  final VoidCallback onToggleAvailability;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      key: const Key('admin_product_details_dialog'),
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ProductImagePreview(
                    preset: product.imagePreset,
                    size: 68,
                    borderRadius: 16,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        BaseText(
                          value: product.name,
                          showTranslation: false,
                          style: boldTextStyle(
                            fontSize: fontSize20,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            ProductStatusBadge(isActive: product.isActive),
                            BaseText(
                              value: product.isActive
                                  ? 'Available for product catalogue'
                                  : 'Not available for new orders',
                              showTranslation: false,
                              style: regularTextStyle(
                                fontSize: fontSize12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    _detailRow('Category', product.category),
                    const Divider(height: 18, color: AppColors.border),
                    _detailRow('Unit', product.unit),
                    const Divider(height: 18, color: AppColors.border),
                    _detailRow(
                      'Price (INR)',
                      product.formattedPrice,
                      valueColor: AppColors.primary,
                      isBoldValue: true,
                    ),
                    const Divider(height: 18, color: AppColors.border),
                    _detailRow('Last Updated', product.lastUpdated),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              BaseText(
                value: 'Description',
                showTranslation: false,
                style: boldTextStyle(
                  fontSize: fontSize13,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              BaseText(
                value: product.description.trim().isNotEmpty
                    ? product.description
                    : 'No product description added.',
                showTranslation: false,
                style: regularTextStyle(
                  fontSize: fontSize13,
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 22),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      onToggleAvailability();
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: product.isActive
                          ? AppColors.error
                          : AppColors.primary,
                      side: BorderSide(
                        color: product.isActive
                            ? AppColors.error
                            : AppColors.primary,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    child: BaseText(
                      value: product.isActive
                          ? 'Deactivate Product'
                          : 'Activate Product',
                      showTranslation: false,
                      style: semiBoldTextStyle(
                        fontSize: fontSize13,
                        color: product.isActive
                            ? AppColors.error
                            : AppColors.primary,
                      ),
                    ),
                  ),
                  AppButton(
                    key: const Key('admin_product_details_edit_button'),
                    text: 'Edit Product',
                    leadingIcon: const Icon(
                      Icons.edit_outlined,
                      size: 17,
                      color: AppColors.surface,
                    ),
                    onPressed: () {
                      Navigator.of(context).pop();
                      onEdit();
                    },
                    height: 44,
                    borderRadius: 12,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detailRow(
    String label,
    String value, {
    Color valueColor = AppColors.textPrimary,
    bool isBoldValue = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        BaseText(
          value: label,
          showTranslation: false,
          style: mediumTextStyle(
            fontSize: fontSize13,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: BaseText(
            value: value,
            showTranslation: false,
            textAlign: TextAlign.right,
            style: isBoldValue
                ? boldTextStyle(fontSize: fontSize15, color: valueColor)
                : semiBoldTextStyle(fontSize: fontSize13, color: valueColor),
          ),
        ),
      ],
    );
  }
}
