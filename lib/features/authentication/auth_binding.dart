import 'package:get/get.dart';

import 'auth_controller.dart';
import 'auth_repository.dart';
import 'supabase_auth_repository.dart';

class AuthBinding extends Bindings {
  @override
  void dependencies() {
    final repo = Get.isRegistered<AuthRepository>()
        ? Get.find<AuthRepository>()
        : SupabaseAuthRepository();
    Get.lazyPut<AuthController>(() => AuthController(authRepository: repo));
  }
}
