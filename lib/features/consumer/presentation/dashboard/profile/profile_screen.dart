import 'package:flutter/material.dart';

import '../../../../../core/base_view/base_view.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/font_sizes.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../../../core/widgets/base_text.dart';
import '../../widgets/consumer_dashboard_widgets.dart';
import 'profile_controller.dart';

class ConsumerProfileScreen extends BaseView<ConsumerProfileController> {
  ConsumerProfileScreen({super.key});

  @override
  Color pageBackgroundColor() => AppColors.background;

  @override
  Widget body(BuildContext context) {
    final user = controller.currentUser;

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
                    _buildProfileHeaderCard(
                      name: user?.name ?? 'Customer Name Placeholder',
                      phone: user?.formattedPhone ?? '+91 —',
                    ),
                    const SizedBox(height: 14),
                    _buildAddressCard(),
                    const SizedBox(height: 20),
                    _buildGroupTitle('Delivery & Packaging'),
                    const SizedBox(height: 8),
                    _ProfileMenuTile(
                      key: const Key('profile_delivery_instructions'),
                      icon: Icons.edit_note_rounded,
                      title: 'Delivery Instructions',
                      subtitle: 'Ring bell, leave at door, or gate notes',
                      onTap: controller.openDeliveryInstructions,
                    ),
                    const SizedBox(height: 10),
                    _ProfileMenuTile(
                      key: const Key('profile_bottle_return'),
                      icon: Icons.recycling_rounded,
                      title: 'Empty Glass Bottle Return',
                      subtitle: 'View bottle return placeholders and process',
                      onTap: controller.openBottleReturn,
                    ),
                    const SizedBox(height: 20),
                    _buildGroupTitle('Preferences & Support'),
                    const SizedBox(height: 8),
                    _ProfileMenuTile(
                      key: const Key('profile_notification_prefs'),
                      icon: Icons.notifications_none_rounded,
                      title: 'Notification Preferences',
                      subtitle: 'Delivery, wallet, and offer alerts',
                      onTap: controller.openNotificationPreferences,
                    ),
                    const SizedBox(height: 10),
                    _ProfileMenuTile(
                      key: const Key('profile_support'),
                      icon: Icons.support_agent_rounded,
                      title: 'Complaints & Support',
                      subtitle: 'Raise a complaint, FAQs, and help',
                      onTap: controller.openSupport,
                    ),
                    const SizedBox(height: 10),
                    _ProfileMenuTile(
                      key: const Key('profile_about'),
                      icon: Icons.info_outline_rounded,
                      title: 'About & Legal',
                      subtitle: 'About Worli Dairy, privacy policy, and terms',
                      onTap: controller.openAboutLegal,
                    ),
                    const SizedBox(height: 24),
                    AppButton(
                      key: const Key('consumer_logout_button'),
                      text: 'Logout',
                      width: double.infinity,
                      height: 48,
                      borderRadius: 12,
                      backgroundColor: AppColors.error,
                      textColor: AppColors.surface,
                      leadingIcon: const Icon(
                        Icons.logout_rounded,
                        size: 18,
                        color: AppColors.surface,
                      ),
                      onPressed: controller.logout,
                    ),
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
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  BaseText(
                    value: 'Profile',
                    showTranslation: false,
                    style: boldTextStyle(
                      fontSize: fontSize20,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  BaseText(
                    value:
                        'Manage your account details, delivery preferences, and support.',
                    showTranslation: false,
                    style: regularTextStyle(
                      fontSize: fontSize13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeaderCard({
    required String name,
    required String phone,
  }) {
    return ConsumerDashboardCard(
      child: Row(
        children: [
          Container(
            height: 58,
            width: 58,
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.person_outline_rounded,
              color: AppColors.primary,
              size: 30,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BaseText(
                  value: name,
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: fontSize17,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                BaseText(
                  value: phone,
                  showTranslation: false,
                  style: regularTextStyle(
                    fontSize: fontSize13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          OutlinedButton(
            key: const Key('profile_edit_button'),
            onPressed: controller.openEditProfile,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              minimumSize: Size.zero,
            ),
            child: BaseText(
              value: 'Edit Profile',
              showTranslation: false,
              style: semiBoldTextStyle(
                fontSize: fontSize12,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddressCard() {
    return ConsumerDashboardCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 42,
            width: 42,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: const Icon(
              Icons.location_on_outlined,
              size: 20,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BaseText(
                  value: 'Delivery Address',
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: fontSize14,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                BaseText(
                  value: 'Saved delivery address placeholder',
                  showTranslation: false,
                  style: regularTextStyle(
                    fontSize: fontSize13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            key: const Key('profile_edit_address_button'),
            onPressed: controller.openDeliveryAddress,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              minimumSize: Size.zero,
            ),
            child: BaseText(
              value: 'Edit Address',
              showTranslation: false,
              style: semiBoldTextStyle(
                fontSize: fontSize12,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGroupTitle(String title) {
    return BaseText(
      value: title,
      showTranslation: false,
      style: boldTextStyle(
        fontSize: fontSize15,
        color: AppColors.textPrimary,
      ),
    );
  }
}

class _ProfileMenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ProfileMenuTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                height: 42,
                width: 42,
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.28),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 21, color: AppColors.primary),
              ),
              const SizedBox(width: 12),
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
}
