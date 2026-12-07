import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/base_view/base_view.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/base_text.dart';
import '../widgets/consumer_dashboard_widgets.dart';
import '../widgets/offer_reward_ui_widgets.dart';
import 'offers_rewards_controller.dart';

class ConsumerOffersRewardsScreen
    extends BaseView<ConsumerOffersRewardsController> {
  ConsumerOffersRewardsScreen({super.key});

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
        value: 'Offers & Rewards',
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
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                BaseText(
                  value:
                      'Explore illustrative dairy offer examples, delivery streak progress, and milestone rewards.',
                  showTranslation: false,
                  style: regularTextStyle(
                    fontSize: fontSize13,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 14),
                _buildStreakEntryCard(),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: BaseText(
                        value: 'Available Offers (Illustrative)',
                        showTranslation: false,
                        style: boldTextStyle(
                          fontSize: fontSize16,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    Obx(
                      () => TextButton(
                        key: const Key('offers_toggle_empty_button'),
                        onPressed: controller.toggleEmptyPreview,
                        child: BaseText(
                          value: controller.showEmptyPreview.value
                              ? 'Show Examples'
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
                ),
                const SizedBox(height: 8),
                Obx(() {
                  if (controller.showEmptyPreview.value) {
                    return _buildEmptyState();
                  }

                  return Column(
                    children: controller.offers
                        .map(
                          (offer) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: OfferListingCard(
                              offer: offer,
                              onViewDetails: () =>
                                  controller.openOfferDetails(offer),
                            ),
                          ),
                        )
                        .toList(),
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStreakEntryCard() {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        key: const Key('open_delivery_streak_button'),
        onTap: controller.openDeliveryStreak,
        borderRadius: BorderRadius.circular(18),
        child: ConsumerDashboardCard(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.local_fire_department_rounded,
                  size: 26,
                  color: AppColors.reward,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BaseText(
                      value: 'Delivery Streak & Milestones',
                      showTranslation: false,
                      style: boldTextStyle(
                        fontSize: fontSize15,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    BaseText(
                      value:
                          'View streak placeholder, 7/30/90-day milestones, and rules',
                      showTranslation: false,
                      style: regularTextStyle(
                        fontSize: fontSize12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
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
    );
  }

  Widget _buildEmptyState() {
    return ConsumerDashboardCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Container(
            height: 56,
            width: 56,
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.28),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.local_offer_outlined,
              size: 28,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 14),
          BaseText(
            value: 'No Offers Available',
            showTranslation: false,
            textAlign: TextAlign.center,
            style: boldTextStyle(
              fontSize: fontSize17,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          BaseText(
            value:
                'Eligible promotional offers and recharge bonuses will appear here when available.',
            showTranslation: false,
            textAlign: TextAlign.center,
            style: regularTextStyle(
              fontSize: fontSize13,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
