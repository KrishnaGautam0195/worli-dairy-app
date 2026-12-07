import 'package:get/get.dart';

import '../../../../core/routes/app_routes.dart';
import '../../models/offer_reward_presentation_item.dart';

class ConsumerOffersRewardsController extends GetxController {
  final RxBool showEmptyPreview = false.obs;

  final List<OfferPresentationItem> offers =
      OfferPresentationItem.illustrativeOffers;

  void toggleEmptyPreview() {
    showEmptyPreview.value = !showEmptyPreview.value;
  }

  void openOfferDetails(OfferPresentationItem offer) {
    Get.toNamed(AppRoutes.consumerOfferDetails, arguments: offer);
  }

  void openDeliveryStreak() {
    Get.toNamed(AppRoutes.consumerDeliveryStreak);
  }
}
