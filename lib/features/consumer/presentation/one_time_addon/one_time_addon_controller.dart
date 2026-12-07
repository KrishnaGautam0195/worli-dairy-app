import 'package:get/get.dart';

import '../../models/product_sample_item.dart';
import '../dashboard/products/products_controller.dart';

class ConsumerOneTimeAddonController extends GetxController {
  final List<ProductSampleItem> products =
      ConsumerProductsController.sampleProducts;

  late final Rx<ProductSampleItem> selectedProduct;
  final RxInt quantity = 1.obs;
  final RxBool isReviewStep = false.obs;
  final RxBool isConfirmed = false.obs;

  @override
  void onInit() {
    super.onInit();
    selectedProduct = products.first.obs;
  }

  void selectProduct(ProductSampleItem product) {
    selectedProduct.value = product;
    isReviewStep.value = false;
  }

  void incrementQuantity() {
    quantity.value++;
  }

  void decrementQuantity() {
    if (quantity.value > 1) {
      quantity.value--;
    }
  }

  void reviewAddon() {
    isReviewStep.value = true;
  }

  void backToEdit() {
    isReviewStep.value = false;
  }

  void confirmAddon() {
    isConfirmed.value = true;
  }

  void done() {
    isConfirmed.value = false;
    isReviewStep.value = false;
    Get.back();
  }
}
