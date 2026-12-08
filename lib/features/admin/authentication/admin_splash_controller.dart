import 'dart:async';

import 'package:get/get.dart';

import '../../../core/routes/app_routes.dart';
import 'admin_auth_service.dart';

/// Controls the one-time Admin Web splash display before showing Admin Login.
class AdminSplashController extends GetxController {
  AdminSplashController({
    this.navigateToLogin = true,
    this.splashDuration = const Duration(milliseconds: 1500),
  });

  final bool navigateToLogin;
  final Duration splashDuration;

  Timer? _timer;

  @override
  void onInit() {
    super.onInit();
    _startSplashTimer();
  }

  void _startSplashTimer() {
    _timer?.cancel();
    _timer = Timer(splashDuration, _completeSplash);
  }

  void _completeSplash() {
    if (isClosed) return;

    if (Get.isRegistered<AdminMockAuthService>()) {
      Get.find<AdminMockAuthService>().markSplashCompleted();
    }

    if (navigateToLogin) {
      Get.offAllNamed(AppRoutes.adminLogin);
    }
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }
}
