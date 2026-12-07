import 'package:get/get.dart';

import '../../../../core/routes/app_routes.dart';
import '../../models/product_sample_item.dart';
import '../dashboard/products/products_controller.dart';

class ConsumerProductDetailsController extends GetxController {
  late final ProductSampleItem product;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is ProductSampleItem) {
      product = args;
    } else {
      product = ConsumerProductsController.sampleProducts.first;
    }
  }

  void onSubscribeTap() {
    Get.toNamed(AppRoutes.consumerCreateSubscription, arguments: product);
  }
}
