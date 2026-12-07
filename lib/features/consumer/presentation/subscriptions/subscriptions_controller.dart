import 'package:get/get.dart';

import '../../../../core/routes/app_routes.dart';
import '../../models/subscription_presentation_item.dart';

class ConsumerSubscriptionsController extends GetxController {
  final RxBool showEmptyPreview = false.obs;

  final List<SubscriptionPresentationItem> placeholderSubscriptions = const [
    SubscriptionPresentationItem.neutralPlaceholder,
  ];

  void toggleEmptyPreview() {
    showEmptyPreview.value = !showEmptyPreview.value;
  }

  void openCreateSubscription() {
    Get.toNamed(AppRoutes.consumerCreateSubscription);
  }

  void openSubscriptionDetails(SubscriptionPresentationItem item) {
    Get.toNamed(AppRoutes.consumerSubscriptionDetails, arguments: item);
  }
}
