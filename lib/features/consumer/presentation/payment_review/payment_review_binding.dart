import 'package:get/get.dart';

import 'payment_review_controller.dart';

class ConsumerPaymentReviewBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ConsumerPaymentReviewController>(
      () => ConsumerPaymentReviewController(),
    );
  }
}
