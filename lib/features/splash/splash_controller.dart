import 'dart:async';
import 'dart:developer';
import 'package:get/get.dart';

import '../../core/constants/app_sharedPref_keys.dart';
import '../../core/routes/app_routes.dart';
import '../../core/services/internet_service.dart';
import '../../core/services/shared_pref_service.dart';
import '../../gen/assets.gen.dart';

class SplashController extends GetxController {
  var appLogo = Assets.images.worliDairyAppLogo.path;

  @override
  void onInit() {
    super.onInit();

    Future.delayed(const Duration(milliseconds: 2500), () async {
      log("Splash Animation Completed");

      /// InternetService
      await Get.putAsync(() async => InternetService(), permanent: true);
      /// InternetService

      var isLoggedIn = SharedPrefService.getBool(AppSharedprefKeys.isLoggedIn) ?? false;
      var isOnboardingComplete = SharedPrefService.getBool(AppSharedprefKeys.isOnboardingShown) ?? false;
      if (isLoggedIn) {
        Get.offAllNamed(AppRoutes.roleSelection);
      } else {
        if (isOnboardingComplete) {
          Get.offAllNamed(AppRoutes.roleSelection);
        } else {
          Get.offAllNamed(AppRoutes.roleSelection);
        }
      }
    });
  }

}