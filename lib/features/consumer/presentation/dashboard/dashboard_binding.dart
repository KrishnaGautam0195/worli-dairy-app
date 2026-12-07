import 'package:get/get.dart';

import 'dashboard_controller.dart';
import 'deliveries/deliveries_controller.dart';
import 'home/home_controller.dart';
import 'products/products_controller.dart';
import 'profile/profile_controller.dart';
import 'wallet/wallet_controller.dart';

class ConsumerDashboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ConsumerDashboardController>(
      () => ConsumerDashboardController(),
    );
    Get.lazyPut<ConsumerHomeController>(() => ConsumerHomeController());
    Get.lazyPut<ConsumerProductsController>(
      () => ConsumerProductsController(),
    );
    Get.lazyPut<ConsumerDeliveriesController>(
      () => ConsumerDeliveriesController(),
    );
    Get.lazyPut<ConsumerWalletController>(() => ConsumerWalletController());
    Get.lazyPut<ConsumerProfileController>(() => ConsumerProfileController());
  }
}
