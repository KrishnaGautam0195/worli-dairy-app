import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../../core/routes/app_routes.dart';
import '../../../authentication/auth_models.dart';
import '../../../authentication/auth_session_service.dart';

class ConsumerDashboardController extends GetxController {
  final AuthSessionService _sessionService = Get.find<AuthSessionService>();

  final RxInt currentIndex = 0.obs;

  @override
  void onInit() {
    super.onInit();
    if (!_sessionService.isAuthenticated ||
        _sessionService.currentRole != UserRole.consumer) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Get.offAllNamed(AppRoutes.roleSelection);
      });
    }
  }

  void changeTab(int index) {
    currentIndex.value = index;
  }
}
