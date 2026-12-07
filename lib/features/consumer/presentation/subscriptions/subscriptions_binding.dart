import 'package:get/get.dart';

import 'subscriptions_controller.dart';

class ConsumerSubscriptionsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ConsumerSubscriptionsController>(
      () => ConsumerSubscriptionsController(),
    );
  }
}
