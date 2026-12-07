import 'package:get/get.dart';

import 'offer_details_controller.dart';

class ConsumerOfferDetailsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ConsumerOfferDetailsController>(
      () => ConsumerOfferDetailsController(),
    );
  }
}
