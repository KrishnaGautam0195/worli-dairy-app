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
      child: Obx(() {
        if (controller.isLoading.value &&
            controller.offers.isEmpty &&
            controller.redemptions.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }

        if (controller.errorMessage.value != null &&
            controller.offers.isEmpty) {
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
                      value: controller.errorMessage.value!,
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
                      onPressed: controller.loadOffersAndRewards,
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: controller.loadOffersAndRewards,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildStreakEntryCard(),
                    const SizedBox(height: 20),
                    BaseText(
                      value: 'Available Offers',
                      showTranslation: false,
                      style: boldTextStyle(
                        fontSize: fontSize16,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (controller.offers.isEmpty)
                      ConsumerDashboardCard(
                        child: BaseText(
                          value: 'No offers are currently available.',
                          showTranslation: false,
                          textAlign: TextAlign.center,
                          style: regularTextStyle(
                            fontSize: fontSize13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      )
                    else
                      ...controller.offers.map(
                        (offer) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _buildOfferCard(offer),
                        ),
                      ),
                    const SizedBox(height: 20),
                    BaseText(
                      value: 'Offer Redemption History',
                      showTranslation: false,
                      style: boldTextStyle(
                        fontSize: fontSize16,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (controller.redemptions.isEmpty)
                      ConsumerDashboardCard(
                        child: BaseText(
                          value: 'No offers have been redeemed yet.',
                          showTranslation: false,
                          style: regularTextStyle(
                            fontSize: fontSize13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      )
                    else
                      ...controller.redemptions.map(
                        (redemption) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _buildRedemptionCard(redemption),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildStreakEntryCard() {
    final s = controller.streak.value;
    final streakText = s.hasStreakData
        ? '${s.currentStreakDays} day streak • ${s.milestones.length} milestone(s)'
        : 'View server-tracked streak progress & rewards';

    return InkWell(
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
                  const SizedBox(height: 2),
                  BaseText(
                    value: streakText,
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
    );
  }

  Widget _buildOfferCard(ConsumerOffer offer) {
    final badgeColor = offer.isEligible
        ? AppColors.delivered
        : AppColors.textSecondary;
    return ConsumerDashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: BaseText(
                  value: offer.name,
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: fontSize16,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: BaseText(
                  value: offer.isEligible ? 'Eligible' : 'Restricted',
                  showTranslation: false,
                  style: semiBoldTextStyle(
                    fontSize: fontSize11,
                    color: badgeColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          BaseText(
            value: offer.benefitSummary,
            showTranslation: false,
            style: semiBoldTextStyle(
              fontSize: fontSize13,
              color: AppColors.primary,
            ),
          ),
          if (offer.description != null && offer.description!.isNotEmpty) ...[
            const SizedBox(height: 4),
            BaseText(
              value: offer.description!,
              showTranslation: false,
              style: regularTextStyle(
                fontSize: fontSize12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
          if (offer.eligibilityMessage != null &&
              offer.eligibilityMessage!.isNotEmpty) ...[
            const SizedBox(height: 4),
            BaseText(
              value: offer.eligibilityMessage!,
              showTranslation: false,
              style: regularTextStyle(fontSize: fontSize12, color: badgeColor),
            ),
          ],
          const SizedBox(height: 12),
          AppButton(
            key: Key('offer_preview_${offer.id}'),
            text: 'Preview Offer',
            height: 40,
            borderRadius: 10,
            backgroundColor: AppColors.primary,
            textColor: AppColors.surface,
            onPressed: () => controller.openOfferDetails(offer),
          ),
        ],
      ),
    );
  }

  Widget _buildRedemptionCard(OfferRedemptionRecord redemption) {
    return ConsumerDashboardCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BaseText(
                  value: redemption.offerNameSnapshot,
                  showTranslation: false,
                  style: semiBoldTextStyle(
                    fontSize: fontSize14,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                BaseText(
                  value:
                      'Saved ${InrFormatter.formatPaise(redemption.discountAmountPaise)} • Final ${InrFormatter.formatPaise(redemption.finalPayablePaise)}',
                  showTranslation: false,
                  style: regularTextStyle(
                    fontSize: fontSize12,
                    color: AppColors.delivered,
                  ),
                ),
              ],
            ),
          ),
          BaseText(
            value: IstTimeUtils.formatDisplayDate(redemption.redeemedAt),
            showTranslation: false,
            style: regularTextStyle(
              fontSize: fontSize11,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
