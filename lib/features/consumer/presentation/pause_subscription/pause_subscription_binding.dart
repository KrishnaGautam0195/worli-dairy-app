import 'package:get/get.dart';

import 'pause_subscription_controller.dart';

class ConsumerPauseSubscriptionBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ConsumerPauseSubscriptionController>(
      () => ConsumerPauseSubscriptionController(),
    );
  }
}
