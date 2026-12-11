import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/base_view/base_view.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/font_sizes.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../../../core/widgets/base_text.dart';
import '../../widgets/rider_profile_widgets.dart';
import '../../widgets/rider_route_widgets.dart';
import 'profile_controller.dart';

class RiderProfileScreen extends BaseView<RiderProfileController> {
  RiderProfileScreen({super.key});

  @override
  Color pageBackgroundColor() => AppColors.background;

  @override
  PreferredSizeWidget? appBar() {
    return AppBar(
      backgroundColor: AppColors.background,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(
        key: const Key('rider_profile_back_to_dashboard'),
        tooltip: "Back to Today's Route",
        onPressed: controller.returnToDashboard,
        icon: const Icon(
          Icons.arrow_back_rounded,
          color: AppColors.textPrimary,
        ),
      ),
      title: BaseText(
        value: 'My Profile',
        showTranslation: false,
        style: boldTextStyle(
          fontSize: fontSize22,
          color: AppColors.textPrimary,
        ),
      ),
      actions: [
        IconButton(
          key: const Key('rider_profile_refresh_button'),
          tooltip: 'Refresh Profile',
          onPressed: controller.refreshProfile,
          icon: const Icon(Icons.refresh_rounded, color: AppColors.primary),
        ),
      ],
    );
  }

  @override
  Widget body(BuildContext context) {
    return SafeArea(
      top: false,
      child: Obx(() {
        final isLoading = controller.isLoading;
        final error = controller.errorMessage;
        final profile = controller.profile;

        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: controller.refreshProfile,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (isLoading && profile == null)
                      const RiderProfileLoadingPlaceholder()
                    else if (error != null && profile == null)
                      RiderErrorStateCard(
                        title: 'Unable to Load Profile',
                        message: error,
                        onRetry: controller.refreshProfile,
                      )
                    else if (profile == null)
                      const RiderRouteMessageStateCard(
                        icon: Icons.person_off_outlined,
                        title: 'Rider profile unavailable',
                        description: 'No verified Rider profile record was found for this account.',
                        badgeText: 'Missing Backend Profile',
                      )
                    else ...[
                      RiderProfileHeaderCard(profile: profile),
                      const SizedBox(height: 14),
                      RiderPersonalInfoCard(
                        profile: profile,
                        settings: controller.settings,
                      ),
                      const SizedBox(height: 14),
                      RiderSettingsCard(
                        onNotificationPreferences:
                            controller.openNotificationPreferencesSheet,
                        onOpenPendingSync: controller.openPendingSync,
                        onHelpAndSupport: controller.openHelpAndSupportDialog,
                        onAboutWorliDairy: controller.openAboutWorliDairyDialog,
                      ),
                    ],
                    const SizedBox(height: 18),
                    SizedBox(
                      height: 50,
                      child: OutlinedButton.icon(
                        key: const Key('rider_logout_button'),
                        onPressed: controller.promptLogoutConfirmation,
                        style: OutlinedButton.styleFrom(
                          backgroundColor: AppColors.surface,
                          foregroundColor: AppColors.error,
                          side: BorderSide(
                            color: AppColors.error.withValues(alpha: 0.45),
                            width: 1.2,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(Icons.logout_rounded, size: 19),
                        label: BaseText(
                          value: 'Logout',
                          showTranslation: false,
                          style: boldTextStyle(
                            fontSize: fontSize15,
                            color: AppColors.error,
                          ),
                        ),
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
}
