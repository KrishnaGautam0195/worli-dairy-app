import 'package:get/get.dart';

import '../../models/offer_reward_presentation_item.dart';

class ConsumerOfferDetailsController extends GetxController {
  late final OfferPresentationItem offer;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is OfferPresentationItem) {
      offer = args;
    } else {
      offer = OfferPresentationItem.illustrativeOffers.first;
    }
  }
}
