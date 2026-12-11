import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/routes/app_routes.dart';
import '../../../../../core/utils/font_sizes.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../../../core/widgets/base_text.dart';
import '../../../../authentication/auth_session_service.dart';
import '../../../data/rider_repository.dart';
import '../../../models/rider_models.dart';
import '../../widgets/rider_profile_widgets.dart';
import '../dashboard_controller.dart';

class RiderProfileController extends GetxController {
  RiderProfileController({RiderRepository? repository})
    : _injectedRepository = repository;

  final RiderRepository? _injectedRepository;
  final AuthSessionService _sessionService = Get.find<AuthSessionService>();

  RiderDashboardController? get _dashboard =>
      Get.isRegistered<RiderDashboardController>()
      ? Get.find<RiderDashboardController>()
      : null;

  RiderRepository get _repository =>
      _injectedRepository ?? RiderRepositoryResolver.resolve();

  final Rxn<RiderProfileDetails> _standaloneProfile =
      Rxn<RiderProfileDetails>();
  final Rx<RiderOperationalSettings> _standaloneSettings =
      const RiderOperationalSettings().obs;
  final RxBool _standaloneLoading = false.obs;
  final RxnString _standaloneError = RxnString();

  final RxBool routeAlertsEnabled = true.obs;
  final RxBool shiftRemindersEnabled = true.obs;

  RiderProfileDetails? get profile =>
      _dashboard?.routeSnapshot.value?.profile ?? _standaloneProfile.value;

  RiderOperationalSettings get settings =>
      _dashboard?.routeSnapshot.value?.settings ?? _standaloneSettings.value;

  bool get isLoading => _dashboard?.isLoading.value ?? _standaloneLoading.value;

  String? get errorMessage =>
      _dashboard?.errorMessage.value ?? _standaloneError.value;

  @override
  void onInit() {
    super.onInit();
    if (_dashboard == null) {
      unawaited(refreshProfile());
    }
  }

  Future<void> refreshProfile() async {
    final dash = _dashboard;
    if (dash != null) {
      await dash.refreshAll();
      return;
    }

    _standaloneLoading.value = true;
    _standaloneError.value = null;
    try {
      final results = await Future.wait([
        _repository.fetchRiderProfile(),
        _repository.fetchOperationalSettings(),
      ]);
      _standaloneProfile.value = results[0] as RiderProfileDetails?;
      _standaloneSettings.value = results[1] as RiderOperationalSettings;
    } on RiderApiException catch (e) {
      _standaloneError.value = e.message;
    } catch (_) {
      _standaloneError.value = 'Unable to load your Rider profile.';
    } finally {
      _standaloneLoading.value = false;
    }
  }

  void openPendingSync() {
    Get.toNamed(AppRoutes.riderPendingSync);
  }

  void openNotificationPreferencesSheet() {
    Get.bottomSheet<void>(
      RiderNotificationPreferencesSheet(
        routeAlertsEnabled: routeAlertsEnabled,
        shiftRemindersEnabled: shiftRemindersEnabled,
        onClose: () => Get.back<void>(),
      ),
      isScrollControlled: true,
    );
  }

  void openHelpAndSupportDialog() {
    _openInfoDialog(
      title: 'Hub Operations Info',
      subtitle: 'Worli Dairy Delivery Window (${settings.businessTimezone})',
      bodyText:
          'Daily Delivery Lockout: ${settings.lockoutDisplay}\n'
          'Orders not finalized before lockout are automatically marked '
          'Not Delivered (missed delivery window) with no customer charge.',
    );
  }

  void openAboutWorliDairyDialog() {
    _openInfoDialog(
      title: 'About Worli Dairy Rider',
      subtitle: settings.businessName,
      bodyText:
          'Worli Dairy delivers fresh dairy products on scheduled morning routes '
          'with proof-of-delivery tracking and offline event synchronization.',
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

  Future<void> confirmLogout() async {
    Get.back<void>();
    await _sessionService.logout();
  }

  void returnToDashboard() {
    if (Get.isRegistered<RiderDashboardController>()) {
      Get.find<RiderDashboardController>().changeTab(0);
    } else {
      Get.back<void>();
    }
  }
}
