import 'package:get/get.dart';

import 'skip_tomorrow_controller.dart';

class ConsumerSkipTomorrowBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ConsumerSkipTomorrowController>(
      () => ConsumerSkipTomorrowController(),
    );
  }
}
