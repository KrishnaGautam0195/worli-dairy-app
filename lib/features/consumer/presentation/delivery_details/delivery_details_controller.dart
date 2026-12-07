import 'package:get/get.dart';

import '../../../../core/routes/app_routes.dart';
import '../../models/delivery_presentation_item.dart';

class ConsumerDeliveryDetailsController extends GetxController {
  late final DeliveryPresentationItem delivery;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is DeliveryPresentationItem) {
      delivery = args;
    } else {
      delivery = DeliveryPresentationItem.upcomingPlaceholder;
    }
  }

  void openDeliveryInstructions() {
    Get.toNamed(AppRoutes.consumerDeliveryInstructions);
  }

  void openOneTimeAddon() {
    Get.toNamed(AppRoutes.consumerOneTimeAddon);
  }
}
