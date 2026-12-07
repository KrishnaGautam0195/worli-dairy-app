import 'package:get/get.dart';

import 'delivery_details_controller.dart';

class ConsumerDeliveryDetailsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ConsumerDeliveryDetailsController>(
      () => ConsumerDeliveryDetailsController(),
    );
  }
}
