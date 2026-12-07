import 'package:get/get.dart';

import '../../../../../core/routes/app_routes.dart';

class ConsumerWalletController extends GetxController {
  void openRechargeWallet() {
    Get.toNamed(AppRoutes.consumerRechargeWallet);
  }

  void openTransactionHistory() {
    Get.toNamed(AppRoutes.consumerTransactionHistory);
  }

  void openMonthlyStatement() {
    Get.toNamed(AppRoutes.consumerMonthlyStatement);
  }
}
