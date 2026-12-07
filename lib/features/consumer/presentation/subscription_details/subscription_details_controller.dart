import 'package:get/get.dart';

import '../../../../core/routes/app_routes.dart';
import '../../models/subscription_presentation_item.dart';

class ConsumerSubscriptionDetailsController extends GetxController {
  late final SubscriptionPresentationItem subscription;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is SubscriptionPresentationItem) {
      subscription = args;
    } else {
      subscription = SubscriptionPresentationItem.neutralPlaceholder;
    }
  }

  void openChangeQuantity() {
    Get.toNamed(AppRoutes.consumerChangeQuantity, arguments: subscription);
  }

  void openSkipTomorrow() {
    Get.toNamed(AppRoutes.consumerSkipTomorrow, arguments: subscription);
  }

  void openPauseSubscription() {
    Get.toNamed(AppRoutes.consumerPauseSubscription, arguments: subscription);
  }
}
