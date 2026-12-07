import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/base_view/base_view.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/base_text.dart';
import '../../models/subscription_presentation_item.dart';
import '../widgets/consumer_dashboard_widgets.dart';
import '../widgets/subscription_ui_widgets.dart';
import 'create_subscription_controller.dart';

class ConsumerCreateSubscriptionScreen
    extends BaseView<ConsumerCreateSubscriptionController> {
  ConsumerCreateSubscriptionScreen({super.key});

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
        value: 'Create Subscription',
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
      if (controller.isConfirmed.value) {
        return Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: SubscriptionConfirmationCard(
                title: 'Subscription Preview Ready',
                message:
                    'Your ${controller.selectedProduct.value.name} (${controller.quantity.value} × ${controller.selectedProduct.value.unit}) subscription summary has been confirmed in static UI preview. Backend creation will be added next.',
                onDone: controller.resetConfirmation,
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
                _buildProductSelectorSection(),
                const SizedBox(height: 16),
                _buildQuantitySection(),
                const SizedBox(height: 16),
                _buildFrequencySection(),
                const SizedBox(height: 16),
                _buildStartDateSection(context),
                const SizedBox(height: 16),
                _buildSummaryCard(),
                const SizedBox(height: 18),
                AppButton(
                  key: const Key('create_subscription_submit_button'),
                  text: 'Create Subscription',
                  width: double.infinity,
                  height: 48,
                  borderRadius: 12,
                  backgroundColor: AppColors.primary,
                  textColor: AppColors.surface,
                  onPressed: controller.submitSubscriptionPreview,
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _buildProductSelectorSection() {
    return ConsumerDashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BaseText(
            value: 'Select Product',
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize16,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 112,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: controller.products.length,
              separatorBuilder: (context, index) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final item = controller.products[index];
                return Obx(() {
                  final isSelected =
                      controller.selectedProduct.value.id == item.id;
                  return InkWell(
                    key: Key('create_sub_product_${item.id}'),
                    onTap: () => controller.selectProduct(item),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      width: 156,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primary.withValues(alpha: 0.08)
                            : AppColors.background,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color:
                              isSelected ? AppColors.primary : AppColors.border,
                          width: isSelected ? 1.5 : 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Icon(
                                item.icon,
                                size: 22,
                                color: AppColors.primary,
                              ),
                              BaseText(
                                value: item.priceLabel,
                                showTranslation: false,
                                style: boldTextStyle(
                                  fontSize: fontSize13,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              BaseText(
                                value: item.name,
                                showTranslation: false,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: semiBoldTextStyle(
                                  fontSize: fontSize13,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              BaseText(
                                value: item.unit,
                                showTranslation: false,
                                style: regularTextStyle(
                                  fontSize: fontSize11,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                });
              },
            ),
          ),
          const SizedBox(height: 12),
          Obx(() {
            final selected = controller.selectedProduct.value;
            return Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Icon(selected.icon, size: 22, color: AppColors.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: BaseText(
                      value: '${selected.name} • ${selected.unit}',
                      showTranslation: false,
                      style: semiBoldTextStyle(
                        fontSize: fontSize14,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  BaseText(
                    value: selected.priceLabel,
                    showTranslation: false,
                    style: boldTextStyle(
                      fontSize: fontSize14,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildQuantitySection() {
    return ConsumerDashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BaseText(
            value: 'Quantity per Delivery',
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize16,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Obx(
            () => Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: BaseText(
                    value:
                        '${controller.quantity.value} × ${controller.selectedProduct.value.unit}',
                    showTranslation: false,
                    style: mediumTextStyle(
                      fontSize: fontSize14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                SubscriptionQuantityStepper(
                  quantity: controller.quantity.value,
                  decrementKey: const Key('create_sub_qty_minus'),
                  incrementKey: const Key('create_sub_qty_plus'),
                  onDecrement: controller.decrementQuantity,
                  onIncrement: controller.incrementQuantity,
                ),
              ],
            ),
          ),
          Obx(() {
            if (controller.quantityError.value.isEmpty) {
              return const SizedBox.shrink();
            }
            return Padding(
              padding: const EdgeInsets.only(top: 8),
              child: BaseText(
                value: controller.quantityError.value,
                showTranslation: false,
                style: regularTextStyle(
                  fontSize: fontSize12,
                  color: AppColors.error,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildFrequencySection() {
    return ConsumerDashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BaseText(
            value: 'Delivery Frequency',
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize16,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Obx(
            () => Wrap(
              spacing: 8,
              runSpacing: 8,
              children: SubscriptionFrequency.values.map((freq) {
                final isSelected = controller.selectedFrequency.value == freq;
                return InkWell(
                  key: Key('freq_${freq.name}'),
                  onTap: () => controller.selectFrequency(freq),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.background,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color:
                            isSelected ? AppColors.primary : AppColors.border,
                      ),
                    ),
                    child: BaseText(
                      value: freq.label,
                      showTranslation: false,
                      style: semiBoldTextStyle(
                        fontSize: fontSize13,
                        color: isSelected
                            ? AppColors.surface
                            : AppColors.textPrimary,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          Obx(() {
            if (controller.selectedFrequency.value !=
                SubscriptionFrequency.selectedWeekdays) {
              return const SizedBox.shrink();
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 14),
                BaseText(
                  value: 'Select Weekdays',
                  showTranslation: false,
                  style: semiBoldTextStyle(
                    fontSize: fontSize13,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: ConsumerCreateSubscriptionController.weekdayOptions
                      .map((day) {
                    final isSelected =
                        controller.selectedWeekdays.contains(day);
                    return InkWell(
                      key: Key('weekday_$day'),
                      onTap: () => controller.toggleWeekday(day),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        width: 46,
                        height: 38,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.background,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.border,
                          ),
                        ),
                        child: BaseText(
                          value: day,
                          showTranslation: false,
                          style: semiBoldTextStyle(
                            fontSize: fontSize12,
                            color: isSelected
                                ? AppColors.surface
                                : AppColors.textPrimary,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                if (controller.weekdayError.value.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  BaseText(
                    value: controller.weekdayError.value,
                    showTranslation: false,
                    style: regularTextStyle(
                      fontSize: fontSize12,
                      color: AppColors.error,
                    ),
                  ),
                ],
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildStartDateSection(BuildContext context) {
    return ConsumerDashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BaseText(
            value: 'Start Date',
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize16,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Obx(
            () => InkWell(
              key: const Key('create_sub_start_date_button'),
              onTap: () => controller.pickStartDate(context),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: controller.startDateError.value.isNotEmpty
                        ? AppColors.error
                        : AppColors.border,
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: 18,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: BaseText(
                        value: controller.startDate.value == null
                            ? 'Select start date'
                            : controller.formattedStartDate,
                        showTranslation: false,
                        style: mediumTextStyle(
                          fontSize: fontSize14,
                          color: controller.startDate.value == null
                              ? AppColors.textSecondary
                              : AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
          ),
          Obx(() {
            if (controller.startDateError.value.isEmpty) {
              return const SizedBox.shrink();
            }
            return Padding(
              padding: const EdgeInsets.only(top: 8),
              child: BaseText(
                value: controller.startDateError.value,
                showTranslation: false,
                style: regularTextStyle(
                  fontSize: fontSize12,
                  color: AppColors.error,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildSummaryCard() {
    return ConsumerDashboardCard(
      child: Obx(() {
        final product = controller.selectedProduct.value;
        final freq = controller.selectedFrequency.value;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BaseText(
              value: 'Subscription Summary',
              showTranslation: false,
              style: boldTextStyle(
                fontSize: fontSize16,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            _summaryRow('Product', '${product.name} (${product.unit})'),
            _summaryRow('Displayed Price', product.priceLabel),
            _summaryRow('Quantity', '${controller.quantity.value}'),
            _summaryRow('Frequency', freq.label),
            if (freq == SubscriptionFrequency.selectedWeekdays)
              _summaryRow('Weekdays', controller.formattedWeekdays),
            _summaryRow('Start Date', controller.formattedStartDate),
          ],
        );
      }),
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
