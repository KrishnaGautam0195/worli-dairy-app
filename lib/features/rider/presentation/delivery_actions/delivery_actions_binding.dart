import 'package:get/get.dart';

import 'delivery_actions_controller.dart';

class RiderDeliveryActionsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<RiderDeliveryActionsController>(
      () => RiderDeliveryActionsController(),
    );
  }
}
