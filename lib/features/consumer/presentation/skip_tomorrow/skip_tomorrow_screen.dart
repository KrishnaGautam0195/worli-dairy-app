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
import 'skip_tomorrow_controller.dart';

class ConsumerSkipTomorrowScreen
    extends BaseView<ConsumerSkipTomorrowController> {
  ConsumerSkipTomorrowScreen({super.key});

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
        value: "Skip Tomorrow's Delivery",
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
                  title: 'Single-Day Skip Preview Confirmed',
                  message:
                      'One scheduled delivery for ${sub.productName} (${sub.quantityDisplay}) was marked as skipped in static UI preview. Your regular schedule remains unchanged.',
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
                        Row(
                          children: [
                            Container(
                              height: 46,
                              width: 46,
                              decoration: BoxDecoration(
                                color: AppColors.accent.withValues(alpha: 0.28),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.event_busy_outlined,
                                size: 24,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  BaseText(
                                    value: 'Scheduled Delivery Date',
                                    showTranslation: false,
                                    style: mediumTextStyle(
                                      fontSize: fontSize12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  BaseText(
                                    value: 'Tomorrow (Date placeholder)',
                                    showTranslation: false,
                                    style: boldTextStyle(
                                      fontSize: fontSize16,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              BaseText(
                                value: sub.productName,
                                showTranslation: false,
                                style: semiBoldTextStyle(
                                  fontSize: fontSize14,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              BaseText(
                                value: '${sub.quantityDisplay} • ${sub.unit}',
                                showTranslation: false,
                                style: regularTextStyle(
                                  fontSize: fontSize13,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        BaseText(
                          value:
                              'This action skips only one scheduled delivery for tomorrow. Subsequent deliveries will continue automatically on your regular schedule.',
                          showTranslation: false,
                          style: regularTextStyle(
                            fontSize: fontSize13,
                            color: AppColors.textSecondary,
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const SubscriptionCutoffInfoBanner(),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 46,
                          child: OutlinedButton(
                            key: const Key('cancel_skip_tomorrow_button'),
                            onPressed: controller.cancel,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.textPrimary,
                              side: const BorderSide(color: AppColors.border),
                              backgroundColor: AppColors.surface,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: BaseText(
                              value: 'Cancel',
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
                          key: const Key('confirm_skip_tomorrow_button'),
                          text: 'Confirm Skip',
                          height: 46,
                          borderRadius: 12,
                          backgroundColor: AppColors.primary,
                          textColor: AppColors.surface,
                          onPressed: controller.confirmSkip,
                        ),
                      ),
                    ],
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
