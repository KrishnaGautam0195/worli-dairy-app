import 'package:get/get.dart';

import 'delivery_instructions_controller.dart';

class ConsumerDeliveryInstructionsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ConsumerDeliveryInstructionsController>(
      () => ConsumerDeliveryInstructionsController(),
    );
  }
}
