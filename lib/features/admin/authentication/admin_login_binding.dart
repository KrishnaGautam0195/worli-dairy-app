import 'package:get/get.dart';

import 'admin_auth_service.dart';
import 'admin_login_controller.dart';
import 'admin_splash_controller.dart';

class AdminLoginBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AdminLoginController>(() => AdminLoginController());

    final hasCompletedSplash =
        Get.isRegistered<AdminMockAuthService>() &&
        Get.find<AdminMockAuthService>().hasCompletedSplash;
    if (!hasCompletedSplash) {
      Get.put<AdminSplashController>(
        AdminSplashController(navigateToLogin: false),
      );
    }
  }
}
