import 'package:get/get.dart';

import 'monthly_statement_controller.dart';

class ConsumerMonthlyStatementBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ConsumerMonthlyStatementController>(
      () => ConsumerMonthlyStatementController(),
    );
  }
}
