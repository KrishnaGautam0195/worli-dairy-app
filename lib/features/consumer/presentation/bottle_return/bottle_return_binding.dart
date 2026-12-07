import 'package:get/get.dart';

import 'bottle_return_controller.dart';

class ConsumerBottleReturnBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ConsumerBottleReturnController>(
      () => ConsumerBottleReturnController(),
    );
  }
}
