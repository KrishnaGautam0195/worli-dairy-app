import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'core/config/supabase_config.dart';
import 'core/services/shared_pref_service.dart';
import 'features/admin/authentication/admin_auth_service.dart';
import 'features/authentication/auth_repository.dart';
import 'features/authentication/auth_session_service.dart';
import 'features/authentication/supabase_auth_repository.dart';

class Initializer {
  static Future<void> init({
    SupabaseConfig? supabaseConfigOverride,
    bool initializeSupabase = true,
  }) async {
    try {
      WidgetsFlutterBinding.ensureInitialized();

      await SharedPrefService.init();

      if (initializeSupabase) {
        await SupabaseBootstrap.ensureInitialized(
          configOverride: supabaseConfigOverride,
        );
      }

      if (!Get.isRegistered<AuthRepository>()) {
        Get.put<AuthRepository>(SupabaseAuthRepository(), permanent: true);
      }

      late final AuthSessionService sessionService;
      if (!Get.isRegistered<AuthSessionService>()) {
        sessionService = Get.put<AuthSessionService>(
          AuthSessionService(),
          permanent: true,
        );
      } else {
        sessionService = Get.find<AuthSessionService>();
      }
      await sessionService.initialize();

      if (!Get.isRegistered<AdminMockAuthService>()) {
        Get.put<AdminMockAuthService>(AdminMockAuthService(), permanent: true);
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
