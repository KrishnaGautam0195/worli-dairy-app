import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/base_text.dart';
import '../../models/consumer_models.dart';

class ProductCatalogCard extends StatelessWidget {
  final ConsumerProduct product;
  final VoidCallback onViewDetails;

  const ProductCatalogCard({
    super.key,
    required this.product,
    required this.onViewDetails,
  });

  @override
  Widget build(BuildContext context) {
    final descriptionText =
        product.description ??
        'Fresh ${product.category.toLowerCase()} (${product.unit}).';

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onViewDetails,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildProductThumbnail(),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: BaseText(
                                  value: product.productName,
                                  showTranslation: false,
                                  style: boldTextStyle(
                                    fontSize: fontSize16,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.accent.withValues(
                                    alpha: 0.35,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: BaseText(
                                  value: product.formattedPrice,
                                  showTranslation: false,
                                  style: boldTextStyle(
                                    fontSize: fontSize14,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              if (product.unit.isNotEmpty)
                                _buildMetaChip(product.unit),
                              _buildMetaChip(product.category),
                            ],
                          ),
                          const SizedBox(height: 8),
                          BaseText(
                            value: descriptionText,
                            showTranslation: false,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: regularTextStyle(
                              fontSize: fontSize13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                AppButton(
                  key: Key('view_details_${product.id}'),
                  text: 'View Details',
                  width: double.infinity,
                  height: 42,
                  borderRadius: 12,
                  backgroundColor: AppColors.primary,
                  textColor: AppColors.surface,
                  trailingIcon: const Icon(
                    Icons.arrow_forward_rounded,
                    size: 17,
                    color: AppColors.surface,
                  ),
                  onPressed: onViewDetails,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProductThumbnail() {
    final hasImage = product.imageUrl != null && product.imageUrl!.isNotEmpty;
    return Container(
      height: 88,
      width: 88,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: hasImage
          ? Image.network(
              product.imageUrl!,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => _buildFallbackIcon(),
            )
          : _buildFallbackIcon(),
    );
  }

  Widget _buildFallbackIcon() {
    return Center(
      child: Container(
        height: 46,
        width: 46,
        decoration: BoxDecoration(
          color: AppColors.accent.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(product.categoryIcon, size: 24, color: AppColors.primary),
      ),
    );
  }

  Widget _buildMetaChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: BaseText(
        value: label,
        showTranslation: false,
        style: mediumTextStyle(
          fontSize: fontSize11,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}
