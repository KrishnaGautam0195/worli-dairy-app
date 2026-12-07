import 'package:get/get.dart';

import 'recharge_wallet_controller.dart';

class ConsumerRechargeWalletBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ConsumerRechargeWalletController>(
      () => ConsumerRechargeWalletController(),
    );
  }
}
