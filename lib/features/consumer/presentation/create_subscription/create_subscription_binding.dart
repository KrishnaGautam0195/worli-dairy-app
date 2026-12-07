import 'package:get/get.dart';

import 'create_subscription_controller.dart';

class ConsumerCreateSubscriptionBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ConsumerCreateSubscriptionController>(
      () => ConsumerCreateSubscriptionController(),
    );
  }
}
