import 'package:get/get.dart';

import 'proof_of_delivery_controller.dart';

class RiderProofOfDeliveryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<RiderProofOfDeliveryController>(
      () => RiderProofOfDeliveryController(),
    );
  }
}
