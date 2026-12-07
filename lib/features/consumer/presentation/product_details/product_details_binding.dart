import 'package:get/get.dart';

import 'product_details_controller.dart';

class ConsumerProductDetailsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ConsumerProductDetailsController>(
      () => ConsumerProductDetailsController(),
    );
  }
}
