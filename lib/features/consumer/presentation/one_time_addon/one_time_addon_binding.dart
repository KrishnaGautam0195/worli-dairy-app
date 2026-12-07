import 'package:get/get.dart';

import 'one_time_addon_controller.dart';

class ConsumerOneTimeAddonBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ConsumerOneTimeAddonController>(
      () => ConsumerOneTimeAddonController(),
    );
  }
}
