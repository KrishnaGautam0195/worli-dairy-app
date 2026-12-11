import 'package:get/get.dart';

import '../../models/consumer_models.dart';

class ConsumerDeliveryDetailsController extends GetxController {
  final Rxn<ConsumerOrder> order = Rxn<ConsumerOrder>();

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is ConsumerOrder) {
      order.value = args;
    }
  }
}
