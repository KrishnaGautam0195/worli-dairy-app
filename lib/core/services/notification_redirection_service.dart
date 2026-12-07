import 'dart:convert';
import 'dart:developer';
import 'package:get/get.dart';
import 'package:worli_dairy_app/core/services/shared_pref_service.dart';

import '../constants/app_sharedPref_keys.dart';

class NotificationRedirectionService {
  /// Helper method to retrieve userId from stored user data
  static String _getUserId() {
    try {
      final jsonStr = SharedPrefService.getString(AppSharedprefKeys.userData);
      if (jsonStr != null && jsonStr.isNotEmpty) {
        final Map<String, dynamic> decoded = jsonDecode(jsonStr);
        return decoded['id'] ?? "";
      }
    } catch (e) {
      log("Error reading userId from SharedPrefService: $e");
    }
    return "";
  }

  /// Handles redirection conditions for both inline notifications list and system tray push notifications.
  static void handleRedirection({
    required String? referenceType,
    required String? referenceId,
    String? redirectScreen,
  }) {
    log("Handling notification redirection: type=$referenceType, id=$referenceId, screen=$redirectScreen");

    if ((referenceType == null || referenceType.isEmpty) && (redirectScreen == null || redirectScreen.isEmpty)) {
      log("Notification referenceType and redirectScreen are both empty. Redirection skipped.");
      return;
    }

    // Switch case for the referenceType mappings
    switch (referenceType) {
      case 'Notifications':
        log("Redirect condition met: train_home -> Train Dashboard Tab");
        _switchToDashboardTab(0);
        break;
      default:
        log("No matching redirect condition for referenceType: $referenceType. Falling back to redirectScreen: $redirectScreen");
        _handleRedirectScreenFallback(redirectScreen, referenceId);
        break;
    }
  }

  /// Optional fallback redirection logic based on the redirectScreen name
  static void _handleRedirectScreenFallback(String? redirectScreen, String? referenceId) {
    if (redirectScreen == null || redirectScreen.isEmpty) return;

    switch (redirectScreen) {
      case 'Notifications':
        break;
      default:
        log("No fallback matching redirectScreen: $redirectScreen");
        break;
    }
  }

  /// Helper method to change dashboard tab safely
  static void _switchToDashboardTab(int index) {
    // try {
    //   if (Get.isRegistered<DashboardController>()) {
    //     final dashboardController = Get.find<DashboardController>();
    //     dashboardController.selectedDashboardIndex.value = index;
    //     if (Get.currentRoute != AppRoutes.dashboard) {
    //       Get.until((route) => Get.currentRoute == AppRoutes.dashboard);
    //     }
    //   } else {
    //     Get.offAllNamed(AppRoutes.dashboard, arguments: index);
    //   }
    // } catch (e) {
    //   log("Error navigating to dashboard tab: $e");
    //   Get.offAllNamed(AppRoutes.dashboard, arguments: index);
    // }
  }

  /// Changes dashboard tab first, then navigates to target route after a short transition delay.
  static void _switchToDashboardAndNavigate({
    required int tabIndex,
    required String routeName,
    required dynamic arguments,
  }) {
    _switchToDashboardTab(tabIndex);
    Future.delayed(const Duration(milliseconds: 350), () {
      Get.toNamed(routeName, arguments: arguments);
    });
  }
}
