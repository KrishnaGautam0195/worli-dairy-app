import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/font_sizes.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../../../core/widgets/base_text.dart';
import '../../../../authentication/auth_session_service.dart';
import '../../../models/rider_profile_presentation_data.dart';
import '../../widgets/rider_profile_widgets.dart';
import '../dashboard_controller.dart';

class RiderProfileController extends GetxController {
  final AuthSessionService _sessionService = Get.find<AuthSessionService>();

  final Rx<RiderProfilePresentationData> profile =
      RiderProfilePresentationData.sampleProfile.obs;
  final Rx<RiderProfileViewState> viewState = RiderProfileViewState.loaded.obs;

  final RxBool routeAlertsEnabled = true.obs;
  final RxBool shiftRemindersEnabled = true.obs;
  final RxBool stockUpdatesEnabled = false.obs;

  void setViewState(RiderProfileViewState state) {
    viewState.value = state;
  }

  void openEditProfileSheet() {
    Get.bottomSheet<void>(
      RiderEditProfileSheet(
        initialProfile: profile.value,
        onSave: (updated) {
          profile.value = updated;
          Get.back<void>();
        },
        onCancel: () => Get.back<void>(),
      ),
      isScrollControlled: true,
    );
  }

  void openNotificationPreferencesSheet() {
    Get.bottomSheet<void>(
      RiderNotificationPreferencesSheet(
        routeAlertsEnabled: routeAlertsEnabled,
        shiftRemindersEnabled: shiftRemindersEnabled,
        stockUpdatesEnabled: stockUpdatesEnabled,
        onClose: () => Get.back<void>(),
      ),
      isScrollControlled: true,
    );
  }

  void openHelpAndSupportDialog() {
    _openInfoDialog(
      title: 'Help & Support',
      subtitle: 'Rider Hub Support (Static Placeholder)',
      bodyText:
          'Hub Support Desk: +91 22 0000 0000 (Placeholder)\n'
          'Morning Shift Support: 5:00 AM – 8:30 AM\n\n'
          'Contact the Worli Dairy hub supervisor for missing crates, '
          'damaged bottles, or route handover assistance.',
    );
  }

  void openAboutWorliDairyDialog() {
    _openInfoDialog(
      title: 'About Worli Dairy',
      subtitle: 'Rider App UI Preview • v1.0.0',
      bodyText:
          'Worli Dairy delivers fresh farm milk and dairy essentials across '
          'assigned morning routes with reliable hub-to-doorstep tracking.',
    );
  }

  void openPrivacyPolicyDialog() {
    _openInfoDialog(
      title: 'Privacy Policy',
      subtitle: 'Legal Information Placeholder',
      bodyText:
          'Rider shift details, delivery records, and contact information '
          'displayed in this app are handled strictly for route operations '
          'within Worli Dairy.',
    );
  }

  void openTermsAndConditionsDialog() {
    _openInfoDialog(
      title: 'Terms & Conditions',
      subtitle: 'Legal Information Placeholder',
      bodyText:
          'Riders are expected to verify hub stock loads before dispatch, '
          'follow customer delivery instructions, and handle returnable bottles '
          'carefully.',
    );
  }

  void _openInfoDialog({
    required String title,
    required String subtitle,
    required String bodyText,
  }) {
    Get.dialog<void>(
      AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            BaseText(
              value: title,
              showTranslation: false,
              style: boldTextStyle(
                fontSize: fontSize18,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            BaseText(
              value: subtitle,
              showTranslation: false,
              style: mediumTextStyle(
                fontSize: fontSize12,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
        content: BaseText(
          value: bodyText,
          showTranslation: false,
          style: regularTextStyle(
            fontSize: fontSize14,
            color: AppColors.textSecondary,
            height: 1.45,
          ),
        ),
        actions: [
          AppButton(
            text: 'Close',
            height: 42,
            borderRadius: 10,
            onPressed: () => Get.back<void>(),
          ),
        ],
      ),
    );
  }

  void promptLogoutConfirmation() {
    Get.dialog<void>(
      AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: BaseText(
          value: 'Logout Confirmation',
          showTranslation: false,
          style: boldTextStyle(
            fontSize: fontSize18,
            color: AppColors.textPrimary,
          ),
        ),
        content: BaseText(
          value:
              'Are you sure you want to logout from the Worli Dairy Rider app?',
          showTranslation: false,
          style: regularTextStyle(
            fontSize: fontSize14,
            color: AppColors.textSecondary,
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            key: const Key('rider_logout_cancel_button'),
            onPressed: () => Get.back<void>(),
            child: Text(
              'Cancel',
              style: semiBoldTextStyle(
                fontSize: fontSize14,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          ElevatedButton(
            key: const Key('rider_logout_confirm_button'),
            onPressed: confirmLogout,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              'Confirm',
              style: semiBoldTextStyle(
                fontSize: fontSize14,
                color: AppColors.surface,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void confirmLogout() {
    Get.back<void>();
    _sessionService.logout();
  }

  void returnToDashboard() {
    if (Get.isRegistered<RiderDashboardController>()) {
      Get.find<RiderDashboardController>().changeTab(0);
    } else {
      Get.back<void>();
    }
  }
}
