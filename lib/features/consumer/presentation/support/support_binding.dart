import 'package:get/get.dart';

import 'support_controller.dart';

class ConsumerSupportBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ConsumerSupportController>(() => ConsumerSupportController());
  }
}
