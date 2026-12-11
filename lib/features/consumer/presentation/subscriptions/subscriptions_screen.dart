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
        TextButton.icon(
          key: const Key('subscriptions_create_button'),
          onPressed: controller.openCreateSubscription,
          icon: const Icon(
            Icons.add_rounded,
            size: 18,
            color: AppColors.primary,
          ),
          label: BaseText(
            value: 'New Plan',
            showTranslation: false,
            style: semiBoldTextStyle(
              fontSize: fontSize13,
              color: AppColors.primary,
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
      if (controller.isLoading.value && controller.subscriptions.isEmpty) {
        return const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        );
      }

      if (controller.errorMessage.value != null &&
          controller.subscriptions.isEmpty) {
        return _buildErrorState(controller.errorMessage.value!);
      }

      if (controller.subscriptions.isEmpty) {
        return _buildEmptyState();
      }

      return RefreshIndicator(
        color: AppColors.primary,
        onRefresh: controller.loadSubscriptions,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: controller.subscriptions
                    .map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: _buildSubscriptionCard(item),
                      ),
                    )
                    .toList(),
              ),
            ),
          ),
        ),
      );
    });
  }

  Widget _buildSubscriptionCard(ConsumerSubscription item) {
    return ConsumerDashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 50,
                width: 50,
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Icon(
                  Icons.local_drink_rounded,
                  size: 24,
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
                            color: item.status.color.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: BaseText(
                            value: item.status.label,
                            showTranslation: false,
                            style: semiBoldTextStyle(
                              fontSize: fontSize11,
                              color: item.status.color,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    BaseText(
                      value:
                          'Qty: ${item.quantity} ${item.productUnit}  •  ${item.frequency.label}',
                      showTranslation: false,
                      style: regularTextStyle(
                        fontSize: fontSize13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    if (item.startDate != null) ...[
                      const SizedBox(height: 2),
                      BaseText(
                        value:
                            'Start: ${IstTimeUtils.formatDisplayDate(item.startDate)}',
                        showTranslation: false,
                        style: regularTextStyle(
                          fontSize: fontSize12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AppButton(
            key: Key('subscription_manage_${item.id}'),
            text: 'View & Manage',
            height: 42,
            borderRadius: 12,
            backgroundColor: AppColors.primary,
            textColor: AppColors.surface,
            onPressed: () => controller.openSubscriptionDetails(item),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConsumerDashboardCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cloud_off_rounded,
                size: 36,
                color: AppColors.error,
              ),
              const SizedBox(height: 10),
              BaseText(
                value: message,
                showTranslation: false,
                textAlign: TextAlign.center,
                style: regularTextStyle(
                  fontSize: fontSize13,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 14),
              AppButton(
                text: 'Retry',
                height: 42,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                borderRadius: 12,
                backgroundColor: AppColors.primary,
                textColor: AppColors.surface,
                onPressed: controller.loadSubscriptions,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConsumerDashboardCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.autorenew_rounded,
                size: 38,
                color: AppColors.primary,
              ),
              const SizedBox(height: 12),
              BaseText(
                value: 'No Subscriptions Yet',
                showTranslation: false,
                style: boldTextStyle(
                  fontSize: fontSize17,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              BaseText(
                value: 'Start a recurring dairy subscription tailored to your morning routine.',
                showTranslation: false,
                textAlign: TextAlign.center,
                style: regularTextStyle(
                  fontSize: fontSize13,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              AppButton(
                key: const Key('subscriptions_empty_create_button'),
                text: 'Create Subscription',
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 24),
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
}
