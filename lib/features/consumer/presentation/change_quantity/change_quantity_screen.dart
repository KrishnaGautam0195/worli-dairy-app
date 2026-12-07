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
    final sub = controller.subscription;

    return SafeArea(
      child: Obx(() {
        if (controller.isConfirmed.value) {
          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: SubscriptionConfirmationCard(
                  title: 'Quantity Change Preview Confirmed',
                  message:
                      'Updated quantity preview set to ${controller.updatedQuantity.value} (${sub.unit}). Subscription records will be updated once connected to the backend.',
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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        BaseText(
                          value: sub.productName,
                          showTranslation: false,
                          style: boldTextStyle(
                            fontSize: fontSize16,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        BaseText(
                          value:
                              'Current Quantity: ${sub.quantityDisplay} • ${sub.unit}',
                          showTranslation: false,
                          style: regularTextStyle(
                            fontSize: fontSize13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  ConsumerDashboardCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        BaseText(
                          value: 'Select New Quantity',
                          showTranslation: false,
                          style: boldTextStyle(
                            fontSize: fontSize16,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: BaseText(
                                value:
                                    'Updated: ${controller.updatedQuantity.value} unit(s)',
                                showTranslation: false,
                                style: semiBoldTextStyle(
                                  fontSize: fontSize14,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            SubscriptionQuantityStepper(
                              quantity: controller.updatedQuantity.value,
                              decrementKey: const Key('change_qty_minus'),
                              incrementKey: const Key('change_qty_plus'),
                              onDecrement: controller.decrement,
                              onIncrement: controller.increment,
                            ),
                          ],
                        ),
                        if (controller.quantityError.value.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          BaseText(
                            value: controller.quantityError.value,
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
                  ConsumerDashboardCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        BaseText(
                          value: 'Confirmation Summary',
                          showTranslation: false,
                          style: boldTextStyle(
                            fontSize: fontSize15,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        BaseText(
                          value:
                              '${sub.productName} will use quantity ${controller.updatedQuantity.value} (${sub.unit}) per scheduled delivery.',
                          showTranslation: false,
                          style: regularTextStyle(
                            fontSize: fontSize13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const SubscriptionCutoffInfoBanner(),
                  const SizedBox(height: 18),
                  AppButton(
                    key: const Key('confirm_quantity_button'),
                    text: 'Confirm Quantity',
                    width: double.infinity,
                    height: 48,
                    borderRadius: 12,
                    backgroundColor: AppColors.primary,
                    textColor: AppColors.surface,
                    onPressed: controller.confirmChange,
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}
