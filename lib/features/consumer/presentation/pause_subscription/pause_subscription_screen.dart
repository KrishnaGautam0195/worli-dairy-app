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
import 'pause_subscription_controller.dart';

class ConsumerPauseSubscriptionScreen
    extends BaseView<ConsumerPauseSubscriptionController> {
  ConsumerPauseSubscriptionScreen({super.key});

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
        value: 'Pause Subscription',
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
          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: SubscriptionConfirmationCard(
                  title: 'Pause Range Preview Confirmed',
                  message:
                      'Pause preview set from ${controller.formatDate(controller.fromDate.value)} to ${controller.formatDate(controller.toDate.value)} (inclusive). Deliveries will resume afterward according to your existing schedule once connected to the backend.',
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
                  _buildDateRangeCard(context),
                  const SizedBox(height: 16),
                  _buildPausePreviewCard(),
                  const SizedBox(height: 16),
                  const SubscriptionCutoffInfoBanner(),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 46,
                          child: OutlinedButton(
                            key: const Key('cancel_pause_subscription_button'),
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
                          key: const Key('confirm_pause_subscription_button'),
                          text: 'Confirm Pause',
                          height: 46,
                          borderRadius: 12,
                          backgroundColor: AppColors.primary,
                          textColor: AppColors.surface,
                          onPressed: controller.confirmPause,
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

  Widget _buildDateRangeCard(BuildContext context) {
    return ConsumerDashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BaseText(
            value: 'Select Pause Date Range',
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize16,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          _DatePickerField(
            key: const Key('pause_from_date_button'),
            label: 'From Date',
            value: controller.formatDate(
              controller.fromDate.value,
              fallback: 'Select From Date',
            ),
            isSelected: controller.fromDate.value != null,
            hasError: controller.dateRangeError.value.isNotEmpty,
            onTap: () => controller.pickFromDate(context),
          ),
          const SizedBox(height: 12),
          _DatePickerField(
            key: const Key('pause_to_date_button'),
            label: 'To Date',
            value: controller.formatDate(
              controller.toDate.value,
              fallback: 'Select To Date',
            ),
            isSelected: controller.toDate.value != null,
            hasError: controller.dateRangeError.value.isNotEmpty,
            onTap: () => controller.pickToDate(context),
          ),
          if (controller.dateRangeError.value.isNotEmpty) ...[
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  size: 16,
                  color: AppColors.error,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: BaseText(
                    value: controller.dateRangeError.value,
                    showTranslation: false,
                    style: regularTextStyle(
                      fontSize: fontSize12,
                      color: AppColors.error,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPausePreviewCard() {
    final fromText = controller.formatDate(controller.fromDate.value);
    final toText = controller.formatDate(controller.toDate.value);

    return ConsumerDashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BaseText(
            value: 'Pause Preview',
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize16,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          _previewRow('Pause starts on', fromText),
          _previewRow('Pause ends on', toText),
          const SizedBox(height: 6),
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
                  value:
                      '• Deliveries are paused throughout the selected date range, including both $fromText and $toText.',
                  showTranslation: false,
                  style: regularTextStyle(
                    fontSize: fontSize13,
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 6),
                BaseText(
                  value:
                      '• Subscription resumes after the pause according to its existing schedule.',
                  showTranslation: false,
                  style: regularTextStyle(
                    fontSize: fontSize13,
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _previewRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: BaseText(
              value: label,
              showTranslation: false,
              style: regularTextStyle(
                fontSize: fontSize13,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          BaseText(
            value: value,
            showTranslation: false,
            style: semiBoldTextStyle(
              fontSize: fontSize13,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _DatePickerField extends StatelessWidget {
  final String label;
  final String value;
  final bool isSelected;
  final bool hasError;
  final VoidCallback onTap;

  const _DatePickerField({
    super.key,
    required this.label,
    required this.value,
    required this.isSelected,
    required this.hasError,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BaseText(
          value: label,
          showTranslation: false,
          style: semiBoldTextStyle(
            fontSize: fontSize13,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: hasError ? AppColors.error : AppColors.border,
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.calendar_month_outlined,
                  size: 18,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: BaseText(
                    value: value,
                    showTranslation: false,
                    style: mediumTextStyle(
                      fontSize: fontSize14,
                      color: isSelected
                          ? AppColors.textPrimary
                          : AppColors.textSecondary,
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
      ],
    );
  }
}
