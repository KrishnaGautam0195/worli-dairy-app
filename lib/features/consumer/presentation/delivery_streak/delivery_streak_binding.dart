import 'package:get/get.dart';

import 'delivery_streak_controller.dart';

class ConsumerDeliveryStreakBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ConsumerDeliveryStreakController>(
      () => ConsumerDeliveryStreakController(),
    );
  }
}
