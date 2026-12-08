import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'admin_auth_service.dart';
import 'admin_login_screen.dart';
import 'admin_splash_screen.dart';

/// Entry gate for `/admin` that plays the Admin Web splash once per session.
class AdminEntryScreen extends StatelessWidget {
  const AdminEntryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<AdminMockAuthService>()) {
      return const AdminLoginScreen();
    }

    final authService = Get.find<AdminMockAuthService>();
    return Obx(
      () => authService.hasCompletedSplash
          ? const AdminLoginScreen()
          : const AdminSplashScreen(),
    );
  }
}
