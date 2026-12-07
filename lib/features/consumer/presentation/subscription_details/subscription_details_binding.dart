import 'package:get/get.dart';

import 'subscription_details_controller.dart';

class ConsumerSubscriptionDetailsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ConsumerSubscriptionDetailsController>(
      () => ConsumerSubscriptionDetailsController(),
    );
  }
}
