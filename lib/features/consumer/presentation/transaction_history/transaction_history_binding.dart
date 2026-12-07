import 'package:get/get.dart';

import 'transaction_history_controller.dart';

class ConsumerTransactionHistoryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ConsumerTransactionHistoryController>(
      () => ConsumerTransactionHistoryController(),
    );
  }
}
