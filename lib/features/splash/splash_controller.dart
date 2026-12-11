import 'dart:async';
import 'dart:developer';

import 'package:get/get.dart';

import '../../core/routes/app_routes.dart';
import '../../core/services/internet_service.dart';
import '../../gen/assets.gen.dart';
import '../authentication/auth_models.dart';
import '../authentication/auth_session_service.dart';

class SplashController extends GetxController {
  var appLogo = Assets.images.worliDairyAppLogo.path;

  @override
  void onInit() {
    super.onInit();

    Future.delayed(const Duration(milliseconds: 2500), () async {
      log("Splash Animation Completed");

      /// InternetService
      await Get.putAsync(() async => InternetService(), permanent: true);

      /// Restore verified mobile session if present; otherwise open Role Selection.
      if (Get.isRegistered<AuthSessionService>()) {
        final session = Get.find<AuthSessionService>();
        final user = session.currentUser;
        if (session.isAuthenticated && user != null && user.isActive) {
          switch (user.role) {
            case UserRole.consumer:
              Get.offAllNamed(AppRoutes.consumerNavigation);
              return;
            case UserRole.rider:
              Get.offAllNamed(AppRoutes.riderNavigation);
              return;
            case UserRole.admin:
              break;
          }
        }
      }

      Get.offAllNamed(AppRoutes.roleSelection);
    });
  }
}
