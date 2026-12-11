import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/font_sizes.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../../../core/widgets/base_text.dart';
import '../models/admin_product_model.dart';
import 'product_image_preview.dart';
import 'product_status_badge.dart';

/// Desktop data table displaying products with actions and availability toggle.
class ProductTable extends StatelessWidget {
  const ProductTable({
    super.key,
    required this.products,
    required this.onViewProduct,
    required this.onEditProduct,
    required this.onToggleAvailability,
  });

  final List<AdminProductModel> products;
  final ValueChanged<AdminProductModel> onViewProduct;
  final ValueChanged<AdminProductModel> onEditProduct;
  final ValueChanged<AdminProductModel> onToggleAvailability;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final tableWidth = constraints.maxWidth < 920
              ? 920.0
              : constraints.maxWidth;

          return ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: tableWidth,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildTableHeader(),
                    const Divider(height: 1, color: AppColors.border),
                    ...products.asMap().entries.map((entry) {
                      final index = entry.key;
                      final product = entry.value;
                      return _buildProductRow(
                        product: product,
                        isLast: index == products.length - 1,
                      );
                    }),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTableHeader() {
    return Container(
      color: AppColors.background,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Row(
        children: [
          Expanded(flex: 4, child: _headerLabel('Product')),
          Expanded(flex: 2, child: _headerLabel('Category')),
          Expanded(flex: 2, child: _headerLabel('Unit')),
          Expanded(flex: 2, child: _headerLabel('Price (INR)')),
          Expanded(flex: 2, child: _headerLabel('Availability')),
          Expanded(flex: 2, child: _headerLabel('Last Updated')),
          SizedBox(width: 158, child: _headerLabel('Actions', alignEnd: true)),
        ],
      ),
    );
  }

  Widget _headerLabel(String text, {bool alignEnd = false}) {
    return BaseText(
      value: text,
      showTranslation: false,
      textAlign: alignEnd ? TextAlign.right : TextAlign.left,
      style: boldTextStyle(
        fontSize: fontSize12,
        color: AppColors.textSecondary,
      ),
    );
  }

  Widget _buildProductRow({
    required AdminProductModel product,
    required bool isLast,
  }) {
    return InkWell(
      key: Key('admin_product_row_${product.id}'),
      onTap: () => onViewProduct(product),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        decoration: BoxDecoration(
          color: product.isActive
              ? null
              : AppColors.background.withValues(alpha: 0.65),
          border: isLast
              ? null
              : const Border(bottom: BorderSide(color: AppColors.border)),
        ),
        child: Opacity(
          opacity: product.isActive ? 1.0 : 0.78,
          child: Row(
            children: [
              Expanded(
                flex: 4,
                child: Row(
                  children: [
                    ProductImagePreview(preset: product.imagePreset, size: 44),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          BaseText(
                            value: product.name,
                            showTranslation: false,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: boldTextStyle(
                              fontSize: fontSize14,
                              color: product.isActive
                                  ? AppColors.textPrimary
                                  : AppColors.textSecondary,
                            ),
                          ),
                          if (product.description.trim().isNotEmpty) ...[
                            const SizedBox(height: 2),
                            BaseText(
                              value: product.description,
                              showTranslation: false,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: regularTextStyle(
                                fontSize: fontSize11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: BaseText(
                    value: product.category,
                    showTranslation: false,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: mediumTextStyle(
                      fontSize: fontSize13,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: BaseText(
                  value: product.unit,
                  showTranslation: false,
                  style: regularTextStyle(
                    fontSize: fontSize13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: BaseText(
                  value: product.formattedPrice,
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: fontSize14,
                    color: AppColors.primary,
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: ProductStatusBadge(isActive: product.isActive),
                ),
              ),
              Expanded(
                flex: 2,
                child: BaseText(
                  value: product.lastUpdated,
                  showTranslation: false,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: regularTextStyle(
                    fontSize: fontSize12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              SizedBox(
                width: 158,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    IconButton(
                      key: Key('admin_product_view_${product.id}'),
                      tooltip: 'View details',
                      onPressed: () => onViewProduct(product),
                      icon: const Icon(
                        Icons.visibility_outlined,
                        size: 19,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    IconButton(
                      key: Key('admin_product_edit_${product.id}'),
                      tooltip: 'Edit product',
                      onPressed: () => onEditProduct(product),
                      icon: const Icon(
                        Icons.edit_outlined,
                        size: 19,
                        color: AppColors.primary,
                      ),
                    ),
                    Tooltip(
                      message: product.isActive
                          ? 'Deactivate product'
                          : 'Activate product',
                      child: Switch.adaptive(
                        key: Key('admin_product_toggle_${product.id}'),
                        value: product.isActive,
                        activeThumbColor: AppColors.surface,
                        activeTrackColor: AppColors.primary,
                        onChanged: (_) => onToggleAvailability(product),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
