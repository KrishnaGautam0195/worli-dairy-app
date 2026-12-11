import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/base_view/base_view.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/base_text.dart';
import '../../models/consumer_models.dart';
import 'product_details_controller.dart';

class ConsumerProductDetailsScreen
    extends BaseView<ConsumerProductDetailsController> {
  ConsumerProductDetailsScreen({super.key});

  @override
  Color pageBackgroundColor() => AppColors.background;

  @override
  PreferredSizeWidget? appBar() {
    return AppBar(
      backgroundColor: AppColors.surface,
      surfaceTintColor: AppColors.surface,
      elevation: 0,
      iconTheme: const IconThemeData(color: AppColors.textPrimary),
      title: BaseText(
        value: 'Product Details',
        showTranslation: false,
        style: boldTextStyle(
          fontSize: fontSize18,
          color: AppColors.textPrimary,
        ),
      ),
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(1),
        child: Divider(height: 1, thickness: 1, color: AppColors.border),
      ),
    );
  }

  @override
  Widget body(BuildContext context) {
    return Obx(() {
      final product = controller.product.value;
      if (product == null) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: BaseText(
              value: 'Product details are unavailable.',
              showTranslation: false,
              style: mediumTextStyle(
                fontSize: fontSize15,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        );
      }

      return SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeroImage(product),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.border),
                  ),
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
                                fontSize: fontSize22,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.accent.withValues(alpha: 0.35),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: BaseText(
                              value: product.formattedPrice,
                              showTranslation: false,
                              style: boldTextStyle(
                                fontSize: fontSize18,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (product.unit.isNotEmpty)
                            _buildInfoPill(
                              icon: Icons.scale_outlined,
                              label: product.unit,
                            ),
                          _buildInfoPill(
                            icon: Icons.category_outlined,
                            label: product.category,
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      const Divider(height: 1, color: AppColors.border),
                      const SizedBox(height: 16),
                      BaseText(
                        value: 'Description',
                        showTranslation: false,
                        style: semiBoldTextStyle(
                          fontSize: fontSize15,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      BaseText(
                        value:
                            product.description ??
                            'Fresh ${product.category.toLowerCase()} delivered in the 5:00 AM – 7:00 AM morning window.',
                        showTranslation: false,
                        style: regularTextStyle(
                          fontSize: fontSize14,
                          color: AppColors.textSecondary,
                          height: 1.5,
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
    });
  }

  Widget _buildHeroImage(ConsumerProduct product) {
    final hasImage = product.imageUrl != null && product.imageUrl!.isNotEmpty;
    return Container(
      height: 200,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: hasImage
          ? Image.network(
              product.imageUrl!,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => _buildFallbackHero(product),
            )
          : _buildFallbackHero(product),
    );
  }

  Widget _buildFallbackHero(ConsumerProduct product) {
    return Center(
      child: Container(
        height: 82,
        width: 82,
        decoration: BoxDecoration(
          color: AppColors.accent.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Icon(product.categoryIcon, size: 42, color: AppColors.primary),
      ),
    );
  }

  Widget _buildInfoPill({required IconData icon, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: AppColors.primary),
          const SizedBox(width: 6),
          BaseText(
            value: label,
            showTranslation: false,
            style: mediumTextStyle(
              fontSize: fontSize12,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget? bottomNavigationBar(BuildContext context) {
    return Obx(() {
      if (controller.product.value == null) return const SizedBox.shrink();
      return Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: SafeArea(
          top: false,
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: OutlinedButton(
                        key: const Key('product_details_addon_button'),
                        onPressed: controller.onOrderAddonTap,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          side: const BorderSide(color: AppColors.primary),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: BaseText(
                          value: 'One-Time Add-on',
                          showTranslation: false,
                          style: semiBoldTextStyle(
                            fontSize: fontSize13,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: AppButton(
                      key: const Key('product_details_subscribe_button'),
                      text: 'Subscribe',
                      height: 48,
                      borderRadius: 12,
                      backgroundColor: AppColors.primary,
                      textColor: AppColors.surface,
                      trailingIcon: const Icon(
                        Icons.arrow_forward_rounded,
                        size: 18,
                        color: AppColors.surface,
                      ),
                      onPressed: controller.onSubscribeTap,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }
}
