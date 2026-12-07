import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/base_view/base_view.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/base_text.dart';
import '../widgets/consumer_dashboard_widgets.dart';
import '../widgets/subscription_ui_widgets.dart';
import 'one_time_addon_controller.dart';

class ConsumerOneTimeAddonScreen
    extends BaseView<ConsumerOneTimeAddonController> {
  ConsumerOneTimeAddonScreen({super.key});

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
        value: 'One-Time Add-on',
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
    return SafeArea(
      child: Obx(() {
        if (controller.isConfirmed.value) {
          final item = controller.selectedProduct.value;
          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: SubscriptionConfirmationCard(
                  title: 'One-Time Add-on Preview Confirmed',
                  message:
                      '${item.name} (${controller.quantity.value} × ${item.unit}) is shown as a one-time addition for tomorrow’s delivery only. No recurring subscription was created.',
                  onDone: controller.done,
                ),
              ),
            ),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildOneTimeNoticeBanner(),
                  const SizedBox(height: 16),
                  if (!controller.isReviewStep.value) ...[
                    _buildProductSelectionSection(),
                    const SizedBox(height: 16),
                    _buildQuantitySection(),
                    const SizedBox(height: 16),
                    _buildSummaryCard(),
                    const SizedBox(height: 18),
                    AppButton(
                      key: const Key('addon_review_button'),
                      text: 'Review Add-on',
                      width: double.infinity,
                      height: 48,
                      borderRadius: 12,
                      backgroundColor: AppColors.primary,
                      textColor: AppColors.surface,
                      onPressed: controller.reviewAddon,
                    ),
                  ] else ...[
                    _buildSummaryCard(),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 46,
                            child: OutlinedButton(
                              onPressed: controller.backToEdit,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.textPrimary,
                                side: const BorderSide(color: AppColors.border),
                                backgroundColor: AppColors.surface,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: BaseText(
                                value: 'Edit',
                                showTranslation: false,
                                style: semiBoldTextStyle(
                                  fontSize: fontSize14,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: AppButton(
                            key: const Key('addon_confirm_button'),
                            text: 'Confirm Add-on',
                            height: 46,
                            borderRadius: 12,
                            backgroundColor: AppColors.primary,
                            textColor: AppColors.surface,
                            onPressed: controller.confirmAddon,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildOneTimeNoticeBanner() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.accent),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.bolt_rounded,
            size: 20,
            color: AppColors.primary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: BaseText(
              value:
                  "One-time add-on for tomorrow's delivery only. This will not create a recurring subscription.",
              showTranslation: false,
              style: semiBoldTextStyle(
                fontSize: fontSize13,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductSelectionSection() {
    return ConsumerDashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BaseText(
            value: 'Choose Add-on Product',
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize16,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          ...controller.products.map((item) {
            final isSelected = controller.selectedProduct.value.id == item.id;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                key: Key('addon_select_${item.id}'),
                onTap: () => controller.selectProduct(item),
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary.withValues(alpha: 0.07)
                        : AppColors.background,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelected ? AppColors.primary : AppColors.border,
                      width: isSelected ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        height: 42,
                        width: 42,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Icon(
                          item.icon,
                          size: 22,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            BaseText(
                              value: item.name,
                              showTranslation: false,
                              style: semiBoldTextStyle(
                                fontSize: fontSize14,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            BaseText(
                              value: '${item.unit} • ${item.priceLabel}',
                              showTranslation: false,
                              style: regularTextStyle(
                                fontSize: fontSize12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.surface,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.border,
                          ),
                        ),
                        child: BaseText(
                          value: isSelected ? 'Selected' : 'Add',
                          showTranslation: false,
                          style: semiBoldTextStyle(
                            fontSize: fontSize12,
                            color: isSelected
                                ? AppColors.surface
                                : AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildQuantitySection() {
    return ConsumerDashboardCard(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BaseText(
                  value: 'Quantity',
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: fontSize16,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                BaseText(
                  value: controller.selectedProduct.value.unit,
                  showTranslation: false,
                  style: regularTextStyle(
                    fontSize: fontSize13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          SubscriptionQuantityStepper(
            quantity: controller.quantity.value,
            decrementKey: const Key('addon_qty_minus'),
            incrementKey: const Key('addon_qty_plus'),
            onDecrement: controller.decrementQuantity,
            onIncrement: controller.incrementQuantity,
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard() {
    final item = controller.selectedProduct.value;
    return ConsumerDashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BaseText(
            value: 'Add-on Summary',
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize16,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          _summaryRow('Product', item.name),
          _summaryRow('Quantity', '${controller.quantity.value}'),
          _summaryRow('Unit', item.unit),
          _summaryRow('Displayed Price', item.priceLabel),
          _summaryRow('Delivery Type', 'One-time add-on for tomorrow'),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: BaseText(
              value: label,
              showTranslation: false,
              style: regularTextStyle(
                fontSize: fontSize13,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: BaseText(
              value: value,
              showTranslation: false,
              textAlign: TextAlign.right,
              style: semiBoldTextStyle(
                fontSize: fontSize13,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
