import 'package:get/get.dart';

import 'delivery_address_controller.dart';

class ConsumerDeliveryAddressBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ConsumerDeliveryAddressController>(
      () => ConsumerDeliveryAddressController(),
    );
  }
}
