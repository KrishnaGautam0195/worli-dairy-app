import 'package:get/get.dart';

import '../../models/subscription_presentation_item.dart';

class ConsumerSkipTomorrowController extends GetxController {
  late final SubscriptionPresentationItem subscription;
  final RxBool isConfirmed = false.obs;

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

  void cancel() => Get.back();

  void confirmSkip() {
    isConfirmed.value = true;
  }

  void done() {
    isConfirmed.value = false;
    Get.back();
  }
}
