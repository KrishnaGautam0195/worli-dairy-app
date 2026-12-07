import 'package:get/get.dart';

import 'transaction_details_controller.dart';

class ConsumerTransactionDetailsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ConsumerTransactionDetailsController>(
      () => ConsumerTransactionDetailsController(),
    );
  }
}
