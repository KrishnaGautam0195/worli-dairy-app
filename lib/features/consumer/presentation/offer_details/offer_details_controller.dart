import 'package:get/get.dart';

import '../../../../core/routes/app_routes.dart';
import '../../data/consumer_repository.dart';
import '../../models/consumer_models.dart';

class ConsumerOfferDetailsController extends GetxController {
  ConsumerOfferDetailsController({ConsumerRepository? repository})
    : _repositoryOverride = repository;

  final ConsumerRepository? _repositoryOverride;
  ConsumerRepository get _repository =>
      _repositoryOverride ?? ConsumerRepositoryResolver.resolve();

  final Rxn<ConsumerOffer> offer = Rxn<ConsumerOffer>();
  final RxList<ConsumerProduct> products = <ConsumerProduct>[].obs;
  final Rxn<ConsumerProduct> selectedProduct = Rxn<ConsumerProduct>();
  final RxInt quantity = 1.obs;
  final RxBool isLoadingPreview = false.obs;
  final Rxn<OfferPreviewResult> previewResult = Rxn<OfferPreviewResult>();
  final RxnString errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is ConsumerOffer) {
      offer.value = args;
    }
    loadProductsAndPreview();
  }

  Future<void> loadProductsAndPreview() async {
    isLoadingPreview.value = true;
    errorMessage.value = null;
    try {
      final list = await _repository.fetchActiveProducts();
      products.assignAll(list);
      if (list.isNotEmpty) {
        selectedProduct.value = list.first;
        await refreshPreview();
      }
    } on ConsumerApiException catch (e) {
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value = 'Unable to load offer preview.';
    } finally {
      isLoadingPreview.value = false;
    }
  }

  Future<void> selectProduct(ConsumerProduct product) async {
    selectedProduct.value = product;
    await refreshPreview();
  }

  Future<void> incrementQuantity() async {
    quantity.value++;
    await refreshPreview();
  }

  Future<void> decrementQuantity() async {
    if (quantity.value > 1) {
      quantity.value--;
      await refreshPreview();
    }
  }

  Future<void> refreshPreview() async {
    final currentOffer = offer.value;
    final currentProduct = selectedProduct.value;
    if (currentOffer == null || currentProduct == null) return;

    isLoadingPreview.value = true;
    errorMessage.value = null;
    try {
      previewResult.value = await _repository.previewOffer(
        offerId: currentOffer.id,
        offerName: currentOffer.name,
        productId: currentProduct.id,
        quantity: quantity.value,
      );
    } on ConsumerApiException catch (e) {
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value = 'Unable to preview offer right now.';
    } finally {
      isLoadingPreview.value = false;
    }
  }

  void applyInAddonOrder() {
    final currentOffer = offer.value;
    if (currentOffer == null) return;
    Get.toNamed(AppRoutes.consumerOneTimeAddon, arguments: currentOffer);
  }
}
