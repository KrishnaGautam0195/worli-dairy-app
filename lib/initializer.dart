import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'core/services/shared_pref_service.dart';
import 'features/admin/authentication/admin_auth_service.dart';
import 'features/authentication/auth_session_service.dart';

class Initializer {
  static Future<void> init() async {
    try {
      WidgetsFlutterBinding.ensureInitialized();

      await SharedPrefService.init();
      if (!Get.isRegistered<AuthSessionService>()) {
        Get.put<AuthSessionService>(AuthSessionService(), permanent: true);
      }
      if (!Get.isRegistered<AdminMockAuthService>()) {
        Get.put<AdminMockAuthService>(
          AdminMockAuthService(),
          permanent: true,
        );
      }

      if (!kIsWeb) {
        _initScreenPreference();
      }
    } catch (err) {
      rethrow;
    }
  }

  static void _initScreenPreference() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  }
}
