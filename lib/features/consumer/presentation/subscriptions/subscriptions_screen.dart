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
import 'subscriptions_controller.dart';

class ConsumerSubscriptionsScreen
    extends BaseView<ConsumerSubscriptionsController> {
  ConsumerSubscriptionsScreen({super.key});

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
        value: 'My Subscriptions',
        showTranslation: false,
        style: boldTextStyle(
          fontSize: fontSize18,
          color: AppColors.textPrimary,
        ),
      ),
      actions: [
        Obx(
          () => TextButton(
            key: const Key('subscriptions_toggle_empty_button'),
            onPressed: controller.toggleEmptyPreview,
            child: BaseText(
              value: controller.showEmptyPreview.value
                  ? 'Show Placeholder'
                  : 'Empty View',
              showTranslation: false,
              style: semiBoldTextStyle(
                fontSize: fontSize12,
                color: AppColors.primary,
              ),
            ),
          ),
        ),
      ],
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(1),
        child: Divider(height: 1, thickness: 1, color: AppColors.border),
      ),
    );
  }

  @override
  Widget body(BuildContext context) {
    return Obx(() {
      if (controller.showEmptyPreview.value) {
        return _buildEmptyState();
      }

      return SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ...controller.placeholderSubscriptions.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _buildSubscriptionCard(item),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _buildSubscriptionCard(SubscriptionPresentationItem item) {
    return ConsumerDashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 54,
                width: 54,
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Icon(
                  item.icon,
                  size: 26,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: BaseText(
                            value: item.productName,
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
                            color: AppColors.accent.withValues(alpha: 0.35),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: BaseText(
                            value: item.statusDisplay,
                            showTranslation: false,
                            style: semiBoldTextStyle(
                              fontSize: fontSize11,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    BaseText(
                      value: '${item.quantityDisplay}  •  ${item.unit}',
                      showTranslation: false,
                      style: mediumTextStyle(
                        fontSize: fontSize13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                _buildDetailRow(
                  icon: Icons.autorenew_rounded,
                  label: 'Frequency',
                  value: item.frequencyDisplay,
                ),
                const SizedBox(height: 8),
                _buildDetailRow(
                  icon: Icons.calendar_today_outlined,
                  label: 'Start Date',
                  value: item.startDateDisplay,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 42,
                  child: OutlinedButton(
                    key: const Key('subscription_view_details_button'),
                    onPressed: () => controller.openSubscriptionDetails(item),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: BaseText(
                      value: 'View Details',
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
                  key: const Key('subscription_manage_button'),
                  text: 'Manage',
                  height: 42,
                  borderRadius: 10,
                  backgroundColor: AppColors.primary,
                  textColor: AppColors.surface,
                  onPressed: () => controller.openSubscriptionDetails(item),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 15, color: AppColors.primary),
        const SizedBox(width: 8),
        BaseText(
          value: '$label: ',
          showTranslation: false,
          style: mediumTextStyle(
            fontSize: fontSize12,
            color: AppColors.textSecondary,
          ),
        ),
        Expanded(
          child: BaseText(
            value: value,
            showTranslation: false,
            style: semiBoldTextStyle(
              fontSize: fontSize12,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(maxWidth: 420),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 60,
                width: 60,
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.28),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.autorenew_rounded,
                  size: 30,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 16),
              BaseText(
                value: 'No Subscriptions Yet',
                showTranslation: false,
                textAlign: TextAlign.center,
                style: boldTextStyle(
                  fontSize: fontSize18,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              BaseText(
                value:
                    'Start a daily, alternate-day, or custom weekday dairy subscription.',
                showTranslation: false,
                textAlign: TextAlign.center,
                style: regularTextStyle(
                  fontSize: fontSize13,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 18),
              AppButton(
                key: const Key('empty_create_subscription_button'),
                text: 'Create Subscription',
                width: double.infinity,
                height: 44,
                borderRadius: 12,
                backgroundColor: AppColors.primary,
                textColor: AppColors.surface,
                onPressed: controller.openCreateSubscription,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget? bottomNavigationBar(BuildContext context) {
    return Obx(() {
      if (controller.showEmptyPreview.value) {
        return const SizedBox.shrink();
      }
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
              child: AppButton(
                key: const Key('subscriptions_create_button'),
                text: 'Create Subscription',
                width: double.infinity,
                height: 48,
                borderRadius: 12,
                backgroundColor: AppColors.primary,
                textColor: AppColors.surface,
                leadingIcon: const Icon(
                  Icons.add_rounded,
                  size: 20,
                  color: AppColors.surface,
                ),
                onPressed: controller.openCreateSubscription,
              ),
            ),
          ),
        ),
      );
    });
  }
}
