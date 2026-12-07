import 'package:get/get.dart';

import 'change_quantity_controller.dart';

class ConsumerChangeQuantityBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ConsumerChangeQuantityController>(
      () => ConsumerChangeQuantityController(),
    );
  }
}
