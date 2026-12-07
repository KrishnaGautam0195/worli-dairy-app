import 'package:get/get.dart';

import '../../models/subscription_presentation_item.dart';

class ConsumerChangeQuantityController extends GetxController {
  late final SubscriptionPresentationItem subscription;
  final RxInt updatedQuantity = 1.obs;
  final RxString quantityError = ''.obs;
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
    updatedQuantity.value =
        subscription.initialQuantity > 0 ? subscription.initialQuantity : 1;
  }

  void increment() {
    updatedQuantity.value++;
    quantityError.value = '';
  }

  void decrement() {
    if (updatedQuantity.value <= 1) {
      quantityError.value = 'Quantity must be at least 1.';
      return;
    }
    updatedQuantity.value--;
    quantityError.value = '';
  }

  void confirmChange() {
    if (updatedQuantity.value <= 0) {
      quantityError.value = 'Quantity must be at least 1.';
      return;
    }
    quantityError.value = '';
    isConfirmed.value = true;
  }

  void done() {
    isConfirmed.value = false;
    Get.back();
  }
}
