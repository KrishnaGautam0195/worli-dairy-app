import 'package:flutter/material.dart';

import '../../../../../core/base_view/base_view.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/font_sizes.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../../../core/widgets/base_text.dart';
import '../../../../../gen/assets.gen.dart';
import '../../widgets/consumer_dashboard_widgets.dart';
import 'home_controller.dart';

class ConsumerHomeScreen extends BaseView<ConsumerHomeController> {
  ConsumerHomeScreen({super.key});

  @override
  Color pageBackgroundColor() => AppColors.background;

  @override
  Widget body(BuildContext context) {
    return Column(
      children: [
        _buildHeader(),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildTodaysDeliveryCard(),
                    const SizedBox(height: 16),
                    _buildMySubscriptionCard(),
                    const SizedBox(height: 16),
                    _buildWalletCard(),
                    const SizedBox(height: 16),
                    _buildDeliveryStreakCard(),
                    const SizedBox(height: 20),
                    _buildOffersAndRewardsSection(),
                    const SizedBox(height: 20),
                    _buildQuickActionsSection(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    height: 40,
                    width: 40,
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Image.asset(
                      Assets.images.worliDairyAppLogo.path,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(
                          Icons.local_drink_rounded,
                          size: 22,
                          color: AppColors.primary,
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        BaseText(
                          value: 'Worli Dairy',
                          showTranslation: false,
                          style: boldTextStyle(
                            fontSize: fontSize15,
                            color: AppColors.primary,
                          ),
                        ),
                        BaseText(
                          value: 'Good morning',
                          showTranslation: false,
                          style: regularTextStyle(
                            fontSize: fontSize13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  InkWell(
                    key: const Key('home_notifications_button'),
                    onTap: controller.onNotificationTap,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      height: 40,
                      width: 40,
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Icon(
                        Icons.notifications_outlined,
                        size: 20,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              InkWell(
                key: const Key('home_address_button'),
                onTap: controller.onAddressTap,
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 16,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: BaseText(
                          value: 'Delivery address placeholder',
                          showTranslation: false,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: mediumTextStyle(
                            fontSize: fontSize12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTodaysDeliveryCard() {
    return ConsumerDashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              BaseText(
                value: "Today's Delivery",
                showTranslation: false,
                style: boldTextStyle(
                  fontSize: fontSize17,
                  color: AppColors.textPrimary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.schedule_rounded,
                      size: 14,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 5),
                    BaseText(
                      value: '5:00 AM – 7:00 AM',
                      showTranslation: false,
                      style: semiBoldTextStyle(
                        fontSize: fontSize12,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Container(
                  height: 32,
                  width: 32,
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.local_shipping_outlined,
                    size: 18,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: BaseText(
                    value: 'Delivery status placeholder',
                    showTranslation: false,
                    style: mediumTextStyle(
                      fontSize: fontSize13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Container(
                  height: 44,
                  width: 44,
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.local_drink_outlined,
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
                        value: 'Product name placeholder',
                        showTranslation: false,
                        style: semiBoldTextStyle(
                          fontSize: fontSize14,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      BaseText(
                        value: 'Quantity: —  •  Unit: —',
                        showTranslation: false,
                        style: regularTextStyle(
                          fontSize: fontSize12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppButton(
            key: const Key('home_view_delivery_details_button'),
            text: 'View Delivery Details',
            width: double.infinity,
            height: 44,
            borderRadius: 12,
            backgroundColor: AppColors.primary,
            textColor: AppColors.surface,
            trailingIcon: const Icon(
              Icons.arrow_forward_rounded,
              size: 18,
              color: AppColors.surface,
            ),
            onPressed: controller.onViewDeliveryDetailsTap,
          ),
        ],
      ),
    );
  }

  Widget _buildMySubscriptionCard() {
    return ConsumerDashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                height: 42,
                width: 42,
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.28),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.autorenew_rounded,
                  size: 22,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: BaseText(
                  value: 'My Subscription',
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: fontSize17,
                    color: AppColors.textPrimary,
                  ),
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BaseText(
                  value: 'Subscribed product details placeholder',
                  showTranslation: false,
                  style: semiBoldTextStyle(
                    fontSize: fontSize14,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                BaseText(
                  value: 'Quantity: —  •  Frequency: —',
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
          SizedBox(
            width: double.infinity,
            height: 44,
            child: OutlinedButton.icon(
              key: const Key('home_manage_subscription_button'),
              onPressed: controller.onManageSubscriptionTap,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary, width: 1.2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.tune_rounded, size: 18),
              label: BaseText(
                value: 'Manage Subscription',
                showTranslation: false,
                style: semiBoldTextStyle(
                  fontSize: fontSize14,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWalletCard() {
    return ConsumerDashboardCard(
      backgroundColor: AppColors.primary,
      borderColor: AppColors.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: BaseText(
                  value: 'My Wallet',
                  showTranslation: false,
                  style: semiBoldTextStyle(
                    fontSize: fontSize15,
                    color: AppColors.surface.withValues(alpha: 0.9),
                  ),
                ),
              ),
              Container(
                height: 36,
                width: 36,
                decoration: BoxDecoration(
                  color: AppColors.surface.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.account_balance_wallet_outlined,
                  size: 19,
                  color: AppColors.accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          BaseText(
            value: '₹—',
            showTranslation: false,
            style: extraBoldTextStyle(
              fontSize: fontSize30,
              color: AppColors.surface,
            ),
          ),
          const SizedBox(height: 4),
          BaseText(
            value: 'Wallet balance placeholder',
            showTranslation: false,
            style: regularTextStyle(
              fontSize: fontSize12,
              color: AppColors.surface.withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 42,
                  child: ElevatedButton(
                    key: const Key('home_recharge_wallet_button'),
                    onPressed: controller.onRechargeWalletTap,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      foregroundColor: AppColors.textPrimary,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                    child: BaseText(
                      value: 'Recharge Wallet',
                      showTranslation: false,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: semiBoldTextStyle(
                        fontSize: fontSize13,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 42,
                  child: OutlinedButton(
                    key: const Key('home_view_transactions_button'),
                    onPressed: controller.onViewTransactionsTap,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.surface,
                      side: BorderSide(
                        color: AppColors.surface.withValues(alpha: 0.6),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                    child: BaseText(
                      value: 'View Transactions',
                      showTranslation: false,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: semiBoldTextStyle(
                        fontSize: fontSize13,
                        color: AppColors.surface,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDeliveryStreakCard() {
    return ConsumerDashboardCard(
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
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: BaseText(
                        value: 'Your Delivery Streak',
                        showTranslation: false,
                        style: boldTextStyle(
                          fontSize: fontSize15,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: BaseText(
                        value: '— Days',
                        showTranslation: false,
                        style: boldTextStyle(
                          fontSize: fontSize12,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                BaseText(
                  value: 'Every morning delivery keeps your streak going.',
                  showTranslation: false,
                  style: regularTextStyle(
                    fontSize: fontSize12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOffersAndRewardsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: BaseText(
                value: 'Offers & Rewards',
                showTranslation: false,
                style: boldTextStyle(
                  fontSize: fontSize17,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            TextButton(
              key: const Key('home_offers_view_all_button'),
              onPressed: controller.onViewAllOffersTap,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: BaseText(
                value: 'View All',
                showTranslation: false,
                style: semiBoldTextStyle(
                  fontSize: fontSize13,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ConsumerDashboardCard(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                height: 46,
                width: 46,
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.local_offer_outlined,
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
                      value: 'Promotional Offers Placeholder',
                      showTranslation: false,
                      style: semiBoldTextStyle(
                        fontSize: fontSize14,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    BaseText(
                      value: 'Dairy offers and seasonal packs will appear here.',
                      showTranslation: false,
                      style: regularTextStyle(
                        fontSize: fontSize12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        InkWell(
          key: const Key('home_rewards_entry_card'),
          onTap: controller.onViewAllOffersTap,
          borderRadius: BorderRadius.circular(18),
          child: ConsumerDashboardCard(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  height: 46,
                  width: 46,
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.card_giftcard_rounded,
                    size: 22,
                    color: AppColors.reward,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BaseText(
                        value: 'Rewards & Milestones',
                        showTranslation: false,
                        style: semiBoldTextStyle(
                          fontSize: fontSize14,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      BaseText(
                        value: 'Milestone progress and rewards placeholder.',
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
      ],
    );
  }

  Widget _buildQuickActionsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BaseText(
          value: 'Quick Actions',
          showTranslation: false,
          style: boldTextStyle(
            fontSize: fontSize17,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: ConsumerQuickActionTile(
                key: const Key('quick_action_browse_products'),
                icon: Icons.storefront_outlined,
                label: 'Browse Products',
                onTap: controller.onBrowseProductsTap,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ConsumerQuickActionTile(
                key: const Key('quick_action_manage_subscription'),
                icon: Icons.autorenew_rounded,
                label: 'Manage Subscription',
                onTap: controller.onManageSubscriptionTap,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: ConsumerQuickActionTile(
                key: const Key('quick_action_delivery_calendar'),
                icon: Icons.calendar_month_outlined,
                label: 'Delivery Calendar',
                onTap: controller.onDeliveryCalendarTap,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ConsumerQuickActionTile(
                key: const Key('quick_action_delivery_instructions'),
                icon: Icons.edit_note_rounded,
                label: 'Delivery Instructions',
                onTap: controller.onDeliveryInstructionsTap,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
