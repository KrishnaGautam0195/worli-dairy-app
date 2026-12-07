import 'package:get/get.dart';

import 'offers_rewards_controller.dart';

class ConsumerOffersRewardsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ConsumerOffersRewardsController>(
      () => ConsumerOffersRewardsController(),
    );
  }
}
