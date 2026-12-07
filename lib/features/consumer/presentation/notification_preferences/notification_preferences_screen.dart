import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/base_view/base_view.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/app_switch_button.dart';
import '../../../../core/widgets/base_text.dart';
import '../widgets/consumer_dashboard_widgets.dart';
import 'notification_preferences_controller.dart';

class ConsumerNotificationPreferencesScreen
    extends BaseView<ConsumerNotificationPreferencesController> {
  ConsumerNotificationPreferencesScreen({super.key});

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
        value: 'Notification Preferences',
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
                ConsumerDashboardCard(
                  child: Obx(
                    () => Column(
                      children: [
                        _PreferenceRow(
                          switchKey: const Key('pref_delivery_updates'),
                          title: 'Delivery updates',
                          subtitle: 'Morning drop-off and schedule reminders',
                          value: controller.deliveryUpdates.value,
                          onChanged: controller.toggleDeliveryUpdates,
                        ),
                        const Divider(height: 20, color: AppColors.border),
                        _PreferenceRow(
                          switchKey: const Key('pref_wallet_updates'),
                          title: 'Wallet updates',
                          subtitle: 'Recharge confirmations and balance notices',
                          value: controller.walletUpdates.value,
                          onChanged: controller.toggleWalletUpdates,
                        ),
                        const Divider(height: 20, color: AppColors.border),
                        _PreferenceRow(
                          switchKey: const Key('pref_offers_rewards'),
                          title: 'Offers and rewards',
                          subtitle: 'Seasonal dairy offers and streak milestones',
                          value: controller.offersAndRewards.value,
                          onChanged: controller.toggleOffersAndRewards,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.info.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppColors.info.withValues(alpha: 0.28),
                    ),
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
                          value:
                              'These toggles demonstrate local UI state only. Push notification delivery will connect in the backend phase.',
                          showTranslation: false,
                          style: mediumTextStyle(
                            fontSize: fontSize12,
                            color: AppColors.info,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PreferenceRow extends StatelessWidget {
  final Key switchKey;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _PreferenceRow({
    required this.switchKey,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BaseText(
                value: title,
                showTranslation: false,
                style: semiBoldTextStyle(
                  fontSize: fontSize14,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              BaseText(
                value: subtitle,
                showTranslation: false,
                style: regularTextStyle(
                  fontSize: fontSize12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        AppSwitchButton(
          key: switchKey,
          isSelected: value,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
