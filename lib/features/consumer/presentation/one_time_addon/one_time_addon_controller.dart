import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/routes/app_routes.dart';
import '../../data/consumer_repository.dart';
import '../../models/consumer_models.dart';

class ConsumerOneTimeAddonController extends GetxController {
  ConsumerOneTimeAddonController({ConsumerRepository? repository})
    : _repositoryOverride = repository;

  final ConsumerRepository? _repositoryOverride;
  ConsumerRepository get _repository =>
      _repositoryOverride ?? ConsumerRepositoryResolver.resolve();

  final RxList<ConsumerProduct> products = <ConsumerProduct>[].obs;
  final RxList<ConsumerAddress> addresses = <ConsumerAddress>[].obs;
  final RxList<ConsumerOffer> availableOffers = <ConsumerOffer>[].obs;
  final Rx<BusinessCutoffSettings> cutoffSettings =
      const BusinessCutoffSettings().obs;

  final RxBool isLoading = true.obs;
  final RxBool isPreviewingOffer = false.obs;
  final RxBool isSubmitting = false.obs;
  final RxnString loadError = RxnString();
  final RxnString submitError = RxnString();

  final Rxn<ConsumerProduct> selectedProduct = Rxn<ConsumerProduct>();
  final Rxn<ConsumerAddress> selectedAddress = Rxn<ConsumerAddress>();
  final Rxn<ConsumerOffer> selectedOffer = Rxn<ConsumerOffer>();
  final Rxn<OfferPreviewResult> offerPreview = Rxn<OfferPreviewResult>();
  final RxInt quantity = 1.obs;
  final Rxn<DateTime> deliveryDate = Rxn<DateTime>();
  final RxString dateError = ''.obs;
  final RxString addressError = ''.obs;
  final RxBool isReviewStep = false.obs;
  final Rxn<AddonOrderResult> confirmedOrder = Rxn<AddonOrderResult>();

  /// Persists across retries of the same logical submission; rotates only when
  /// submission inputs change or a new order starts.
  String? _activeClientRequestId;
  String? get currentClientRequestId => _activeClientRequestId;

  ConsumerProduct? _initialArgProduct;
  ConsumerOffer? _initialArgOffer;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is ConsumerProduct) {
      _initialArgProduct = args;
    } else if (args is ConsumerOffer) {
      _initialArgOffer = args;
    }
    loadFormDependencies();
  }

  DateTime get earliestEligibleDate => IstTimeUtils.earliestEligibleDate(
    cutoffHour: cutoffSettings.value.cutoffHour,
    cutoffMinute: cutoffSettings.value.cutoffMinute,
  );

  String get cutoffExplanation => IstTimeUtils.cutoffExplanation(
    cutoffHour: cutoffSettings.value.cutoffHour,
    cutoffMinute: cutoffSettings.value.cutoffMinute,
  );

  Future<void> loadFormDependencies() async {
    isLoading.value = true;
    loadError.value = null;
    try {
      final results = await Future.wait<dynamic>([
        _repository.fetchActiveProducts(),
        _repository.fetchAddresses(),
        _repository.fetchAvailableOffers(limit: 20),
        _repository.fetchCutoffSettings(),
      ]);

      final loadedProducts = results[0] as List<ConsumerProduct>;
      final loadedAddresses = results[1] as List<ConsumerAddress>;
      final loadedOffers = results[2] as List<ConsumerOffer>;
      cutoffSettings.value = results[3] as BusinessCutoffSettings;

      products.assignAll(loadedProducts);
      addresses.assignAll(loadedAddresses);
      availableOffers.assignAll(loadedOffers);

      if (_initialArgProduct != null &&
          loadedProducts.any((p) => p.id == _initialArgProduct!.id)) {
        selectedProduct.value = loadedProducts.firstWhere(
          (p) => p.id == _initialArgProduct!.id,
        );
      } else if (loadedProducts.isNotEmpty) {
        selectedProduct.value = loadedProducts.first;
      }

      if (loadedAddresses.isNotEmpty) {
        selectedAddress.value = loadedAddresses.firstWhere(
          (a) => a.isDefault,
          orElse: () => loadedAddresses.first,
        );
      }

      if (_initialArgOffer != null &&
          loadedOffers.any((o) => o.id == _initialArgOffer!.id)) {
        selectedOffer.value = loadedOffers.firstWhere(
          (o) => o.id == _initialArgOffer!.id,
        );
      }

      deliveryDate.value ??= earliestEligibleDate;
      if (selectedOffer.value != null && selectedProduct.value != null) {
        await refreshOfferPreview();
      }
    } on ConsumerApiException catch (e) {
      loadError.value = e.message;
    } catch (_) {
      loadError.value = 'Unable to load add-on order options right now.';
    } finally {
      isLoading.value = false;
    }
  }

  void _invalidateRequestId() {
    _activeClientRequestId = null;
    submitError.value = null;
  }

  String _ensureClientRequestId() {
    return _activeClientRequestId ??= RequestIdGenerator.newUuidV4();
  }

  Future<void> selectProduct(ConsumerProduct product) async {
    selectedProduct.value = product;
    isReviewStep.value = false;
    _invalidateRequestId();
    if (selectedOffer.value != null) {
      await refreshOfferPreview();
    }
  }

  void selectAddress(ConsumerAddress address) {
    selectedAddress.value = address;
    addressError.value = '';
    _invalidateRequestId();
  }

  Future<void> openManageAddresses() async {
    await Get.toNamed(AppRoutes.consumerDeliveryAddress);
    await loadFormDependencies();
  }

  Future<void> incrementQuantity() async {
    quantity.value++;
    _invalidateRequestId();
    if (selectedOffer.value != null) {
      await refreshOfferPreview();
    }
  }

  Future<void> decrementQuantity() async {
    if (quantity.value > 1) {
      quantity.value--;
      _invalidateRequestId();
      if (selectedOffer.value != null) {
        await refreshOfferPreview();
      }
    }
  }

  Future<void> pickDeliveryDate(BuildContext context) async {
    final minDate = earliestEligibleDate;
    final current = deliveryDate.value ?? minDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: current.isBefore(minDate) ? minDate : current,
      firstDate: minDate,
      lastDate: minDate.add(const Duration(days: 60)),
    );
    if (picked != null) {
      setDeliveryDate(picked);
    }
  }

  void setDeliveryDate(DateTime date) {
    final normalized = DateTime(date.year, date.month, date.day);
    if (normalized.isBefore(earliestEligibleDate)) {
      dateError.value =
          'Delivery date cannot be earlier than ${IstTimeUtils.formatDisplayDate(earliestEligibleDate)}.';
      return;
    }
    deliveryDate.value = normalized;
    dateError.value = '';
    _invalidateRequestId();
  }

  Future<void> selectOffer(ConsumerOffer? offer) async {
    selectedOffer.value = offer;
    offerPreview.value = null;
    _invalidateRequestId();
    if (offer != null && selectedProduct.value != null) {
      await refreshOfferPreview();
    }
  }

  Future<void> refreshOfferPreview() async {
    final offer = selectedOffer.value;
    final product = selectedProduct.value;
    if (offer == null || product == null) {
      offerPreview.value = null;
      return;
    }
    isPreviewingOffer.value = true;
    try {
      offerPreview.value = await _repository.previewOffer(
        offerId: offer.id,
        offerName: offer.name,
        productId: product.id,
        quantity: quantity.value,
      );
    } on ConsumerApiException catch (e) {
      offerPreview.value = OfferPreviewResult(
        offerId: offer.id,
        offerName: offer.name,
        grossAmountPaise: product.pricePaise * quantity.value,
        discountAmountPaise: 0,
        finalPayablePaise: product.pricePaise * quantity.value,
        isEligible: false,
        reason: e.message,
      );
    } finally {
      isPreviewingOffer.value = false;
    }
  }

  void reviewAddon() {
    if (selectedProduct.value == null) {
      submitError.value = 'Please select an active product.';
      return;
    }
    if (selectedAddress.value == null) {
      addressError.value = 'Please select a delivery address.';
      return;
    }
    final chosenDate = deliveryDate.value ?? earliestEligibleDate;
    if (chosenDate.isBefore(earliestEligibleDate)) {
      dateError.value =
          'Delivery date cannot be earlier than ${IstTimeUtils.formatDisplayDate(earliestEligibleDate)}.';
      return;
    }
    submitError.value = null;
    isReviewStep.value = true;
  }

  void backToEdit() {
    isReviewStep.value = false;
    submitError.value = null;
  }

  Future<void> confirmAddon() async {
    if (isSubmitting.value) return;

    final product = selectedProduct.value;
    final address = selectedAddress.value;
    final chosenDate = deliveryDate.value ?? earliestEligibleDate;
    if (product == null || address == null) {
      submitError.value = 'Please select product, delivery date, and address.';
      return;
    }

    final offer = selectedOffer.value;
    final preview = offerPreview.value;
    final applyOfferId =
        (offer != null && (preview == null || preview.isEligible))
        ? offer.id
        : null;

    // Generate once for this submission, and reuse if the user retries.
    final reqId = _ensureClientRequestId();

    isSubmitting.value = true;
    submitError.value = null;

    try {
      final result = await _repository.createAddonOrder(
        productId: product.id,
        quantity: quantity.value,
        deliveryDate: chosenDate,
        deliveryAddressId: address.id,
        clientRequestId: reqId,
        fallbackProductName: product.productName,
        fallbackUnit: product.unit,
        offerId: applyOfferId,
      );
      confirmedOrder.value = result;
      _activeClientRequestId = null;
    } on ConsumerApiException catch (e) {
      // Preserve _activeClientRequestId intentionally for idempotent retry!
      submitError.value = e.message;
    } catch (_) {
      submitError.value =
          'Unable to submit add-on order right now. Tap Confirm to retry.';
    } finally {
      isSubmitting.value = false;
    }
  }

  void done() {
    confirmedOrder.value = null;
    isReviewStep.value = false;
    _activeClientRequestId = null;
    Get.back();
  }
}
