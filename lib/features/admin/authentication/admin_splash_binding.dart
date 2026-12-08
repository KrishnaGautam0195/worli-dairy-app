import 'package:get/get.dart';

import 'admin_splash_controller.dart';

/// Binding for the root Admin Web splash route (`/`).
class AdminSplashBinding extends Bindings {
  AdminSplashBinding({this.navigateToLogin = true});

  final bool navigateToLogin;

  @override
  void dependencies() {
    Get.put<AdminSplashController>(
      AdminSplashController(navigateToLogin: navigateToLogin),
    );
  }
}
