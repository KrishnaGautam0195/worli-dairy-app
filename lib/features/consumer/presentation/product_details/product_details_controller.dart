import 'package:get/get.dart';

import '../../../../core/routes/app_routes.dart';
import '../../models/consumer_models.dart';

class ConsumerProductDetailsController extends GetxController {
  final Rxn<ConsumerProduct> product = Rxn<ConsumerProduct>();

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is ConsumerProduct) {
      product.value = args;
    }
  }

  void onSubscribeTap() {
    final item = product.value;
    if (item == null) return;
    Get.toNamed(AppRoutes.consumerCreateSubscription, arguments: item);
  }

  void onOrderAddonTap() {
    final item = product.value;
    if (item == null) return;
    Get.toNamed(AppRoutes.consumerOneTimeAddon, arguments: item);
  }
}
