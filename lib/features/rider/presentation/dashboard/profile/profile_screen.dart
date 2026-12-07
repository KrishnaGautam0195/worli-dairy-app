import 'package:flutter/material.dart';

import '../../../../../core/base_view/base_view.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/font_sizes.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../../../core/widgets/base_text.dart';
import '../../../../authentication/auth_models.dart';
import '../../widgets/rider_placeholder_card.dart';
import 'profile_controller.dart';

class RiderProfileScreen extends BaseView<RiderProfileController> {
  RiderProfileScreen({super.key});

  @override
  Color pageBackgroundColor() => AppColors.background;

  @override
  PreferredSizeWidget? appBar() {
    return AppBar(
      backgroundColor: AppColors.surface,
      surfaceTintColor: AppColors.surface,
      elevation: 0,
      automaticallyImplyLeading: false,
      title: BaseText(
        value: 'Profile',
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
    final user = controller.currentUser;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Container(
                  height: 56,
                  width: 56,
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.delivery_dining_rounded,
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
                        value: user?.name ?? 'Rider',
                        showTranslation: false,
                        style: boldTextStyle(
                          fontSize: fontSize18,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      BaseText(
                        value: user?.formattedPhone ?? '+91 —',
                        showTranslation: false,
                        style: regularTextStyle(
                          fontSize: fontSize14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      BaseText(
                        value:
                            'Role: ${user?.role.label ?? 'Rider'} • ${user?.id ?? ''}',
                        showTranslation: false,
                        style: mediumTextStyle(
                          fontSize: fontSize12,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const RiderPlaceholderCard(
            icon: Icons.settings_outlined,
            title: 'Settings',
            badgeText: 'Placeholder',
            description:
                'Shift availability, route alerts, and app preferences will be configured here.',
          ),
          const SizedBox(height: 24),
          AppButton(
            key: const Key('rider_logout_button'),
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
    );
  }
}
