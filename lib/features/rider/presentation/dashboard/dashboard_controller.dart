import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../../core/routes/app_routes.dart';
import '../../../authentication/auth_models.dart';
import '../../../authentication/auth_session_service.dart';
import '../../models/rider_sync_status_models.dart';

class RiderDashboardController extends GetxController {
  final AuthSessionService _sessionService = Get.find<AuthSessionService>();

  final RxInt currentIndex = 0.obs;
  final Rx<RiderNetworkSyncState> syncState = RiderNetworkSyncState.online.obs;

  @override
  void onInit() {
    super.onInit();
    if (!_sessionService.isAuthenticated ||
        _sessionService.currentRole != UserRole.rider) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Get.offAllNamed(AppRoutes.roleSelection);
      });
    }
  }

  void changeTab(int index) {
    currentIndex.value = index;
  }

  void setSyncState(RiderNetworkSyncState state) {
    syncState.value = state;
  }

  void openPendingSync() {
    Get.toNamed(AppRoutes.riderPendingSync);
  }
}
