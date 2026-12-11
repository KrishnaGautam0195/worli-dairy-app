import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/base_view/base_view.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/base_text.dart';
import '../../models/consumer_models.dart';
import '../widgets/consumer_dashboard_widgets.dart';
import '../widgets/subscription_ui_widgets.dart';
import 'change_quantity_controller.dart';

class ConsumerChangeQuantityScreen
    extends BaseView<ConsumerChangeQuantityController> {
  ConsumerChangeQuantityScreen({super.key});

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
        value: 'Change Quantity',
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
        final sub = controller.subscription.value;
        if (sub == null) {
          return Center(
            child: BaseText(
              value: 'Subscription details unavailable.',
              showTranslation: false,
              style: regularTextStyle(
                fontSize: fontSize14,
                color: AppColors.textSecondary,
              ),
            ),
          );
        }

        final confirmation = controller.confirmationResult.value;
        if (confirmation != null) {
          final backendEffective =
              confirmation.effectiveDate ??
              controller.effectiveDate.value ??
              controller.earliestEligibleDate;
          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: SubscriptionConfirmationCard(
                  title: 'Quantity Updated',
                  message:
                      '${sub.productName} quantity updated to ${controller.updatedQuantity.value} ${sub.productUnit}. Effective date returned by server: ${IstTimeUtils.formatDisplayDate(backendEffective)}.',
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
                  ConsumerDashboardCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        BaseText(
                          value: sub.productName,
                          showTranslation: false,
                          style: boldTextStyle(
                            fontSize: fontSize16,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        BaseText(
                          value:
                              'Current Quantity: ${sub.quantity} ${sub.productUnit}',
                          showTranslation: false,
                          style: regularTextStyle(
                            fontSize: fontSize13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            SubscriptionQuantityStepper(
                              quantity: controller.updatedQuantity.value,
                              decrementKey: const Key('qty_decrement_button'),
                              incrementKey: const Key('qty_increment_button'),
                              onDecrement: controller.decrement,
                              onIncrement: controller.increment,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: BaseText(
                                value: sub.productUnit,
                                showTranslation: false,
                                style: mediumTextStyle(
                                  fontSize: fontSize13,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (controller.quantityError.value.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          BaseText(
                            value: controller.quantityError.value,
                            showTranslation: false,
                            style: regularTextStyle(
                              fontSize: fontSize12,
                              color: AppColors.error,
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        BaseText(
                          value: 'Effective Date',
                          showTranslation: false,
                          style: semiBoldTextStyle(
                            fontSize: fontSize14,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        InkWell(
                          key: const Key('qty_effective_date_button'),
                          onTap: () => controller.pickEffectiveDate(context),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.inputBackground,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.inputBorder),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.calendar_today_outlined,
                                  size: 18,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 10),
                                BaseText(
                                  value: IstTimeUtils.formatDisplayDate(
                                    controller.effectiveDate.value ??
                                        controller.earliestEligibleDate,
                                  ),
                                  showTranslation: false,
                                  style: semiBoldTextStyle(
                                    fontSize: fontSize14,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (controller.dateError.value.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          BaseText(
                            value: controller.dateError.value,
                            showTranslation: false,
                            style: regularTextStyle(
                              fontSize: fontSize12,
                              color: AppColors.error,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildCutoffNote(controller.cutoffExplanation),
                  if (controller.submitError.value != null) ...[
                    const SizedBox(height: 14),
                    _buildErrorBanner(controller.submitError.value!),
                  ],
                  const SizedBox(height: 20),
                  AppButton(
                    key: const Key('change_quantity_confirm_button'),
                    text: 'Confirm Quantity Change',
                    width: double.infinity,
                    height: 48,
                    borderRadius: 12,
                    backgroundColor: AppColors.primary,
                    textColor: AppColors.surface,
                    isLoading: controller.isSubmitting.value,
                    onPressed: controller.isSubmitting.value
                        ? () {}
                        : controller.confirmChange,
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildCutoffNote(String text) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.info.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.info.withValues(alpha: 0.28)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            size: 18,
            color: AppColors.info,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: BaseText(
              value: text,
              showTranslation: false,
              style: regularTextStyle(
                fontSize: fontSize12,
                color: AppColors.textPrimary,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorBanner(String text) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
      ),
      child: BaseText(
        value: text,
        showTranslation: false,
        style: mediumTextStyle(fontSize: fontSize13, color: AppColors.error),
      ),
    );
  }
}
