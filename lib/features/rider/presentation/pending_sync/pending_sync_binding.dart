import 'package:get/get.dart';

import 'pending_sync_controller.dart';

class RiderPendingSyncBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<RiderPendingSyncController>(
      () => RiderPendingSyncController(),
    );
  }
}
