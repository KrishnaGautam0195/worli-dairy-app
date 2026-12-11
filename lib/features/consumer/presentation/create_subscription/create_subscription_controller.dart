import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/routes/app_routes.dart';
import '../../data/consumer_repository.dart';
import '../../models/consumer_models.dart';

class ConsumerCreateSubscriptionController extends GetxController {
  ConsumerCreateSubscriptionController({ConsumerRepository? repository})
    : _repositoryOverride = repository;

  final ConsumerRepository? _repositoryOverride;
  ConsumerRepository get _repository =>
      _repositoryOverride ?? ConsumerRepositoryResolver.resolve();

  static const Map<int, String> weekdayOptions = {
    1: 'Mon',
    2: 'Tue',
    3: 'Wed',
    4: 'Thu',
    5: 'Fri',
    6: 'Sat',
    7: 'Sun',
  };

  final RxList<ConsumerProduct> products = <ConsumerProduct>[].obs;
  final RxList<ConsumerAddress> addresses = <ConsumerAddress>[].obs;
  final Rx<BusinessCutoffSettings> cutoffSettings =
      const BusinessCutoffSettings().obs;

  final RxBool isLoading = true.obs;
  final RxBool isSubmitting = false.obs;
  final RxnString loadError = RxnString();
  final RxnString submitError = RxnString();

  final Rxn<ConsumerProduct> selectedProduct = Rxn<ConsumerProduct>();
  final Rxn<ConsumerAddress> selectedAddress = Rxn<ConsumerAddress>();
  final RxInt quantity = 1.obs;
  final Rx<SubscriptionPlanFrequency> selectedFrequency =
      SubscriptionPlanFrequency.daily.obs;
  final RxList<int> selectedWeekdays = <int>[].obs;
  final Rxn<DateTime> startDate = Rxn<DateTime>();

  final RxString quantityError = ''.obs;
  final RxString weekdayError = ''.obs;
  final RxString startDateError = ''.obs;
  final RxString addressError = ''.obs;
  final Rxn<SubscriptionRpcResult> confirmationResult =
      Rxn<SubscriptionRpcResult>();

  ConsumerProduct? _initialArgProduct;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is ConsumerProduct) {
      _initialArgProduct = args;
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
        _repository.fetchCutoffSettings(),
      ]);

      final loadedProducts = results[0] as List<ConsumerProduct>;
      final loadedAddresses = results[1] as List<ConsumerAddress>;
      cutoffSettings.value = results[2] as BusinessCutoffSettings;

      products.assignAll(loadedProducts);
      addresses.assignAll(loadedAddresses);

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
        addressError.value = '';
      }

      startDate.value ??= earliestEligibleDate;
    } on ConsumerApiException catch (e) {
      loadError.value = e.message;
    } catch (_) {
      loadError.value = 'Unable to load subscription options right now.';
    } finally {
      isLoading.value = false;
    }
  }

  void selectProduct(ConsumerProduct product) {
    selectedProduct.value = product;
    submitError.value = null;
  }

  void selectAddress(ConsumerAddress address) {
    selectedAddress.value = address;
    addressError.value = '';
    submitError.value = null;
  }

  Future<void> openManageAddresses() async {
    await Get.toNamed(AppRoutes.consumerDeliveryAddress);
    await loadFormDependencies();
  }

  void incrementQuantity() {
    quantity.value++;
    quantityError.value = '';
  }

  void decrementQuantity() {
    if (quantity.value <= 1) {
      quantityError.value = 'Quantity must be at least 1.';
      return;
    }
    quantity.value--;
    quantityError.value = '';
  }

  void selectFrequency(SubscriptionPlanFrequency frequency) {
    selectedFrequency.value = frequency;
    if (frequency != SubscriptionPlanFrequency.selectedWeekdays) {
      weekdayError.value = '';
    }
  }

  void toggleWeekday(int weekday) {
    if (selectedWeekdays.contains(weekday)) {
      selectedWeekdays.remove(weekday);
    } else {
      selectedWeekdays.add(weekday);
      selectedWeekdays.sort();
    }
    if (selectedWeekdays.isNotEmpty) {
      weekdayError.value = '';
    }
  }

  Future<void> pickStartDate(BuildContext context) async {
    final minDate = earliestEligibleDate;
    final current = startDate.value ?? minDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: current.isBefore(minDate) ? minDate : current,
      firstDate: minDate,
      lastDate: minDate.add(const Duration(days: 365)),
    );
    if (picked != null) {
      setStartDate(picked);
    }
  }

  void setStartDate(DateTime date) {
    final normalized = DateTime(date.year, date.month, date.day);
    if (normalized.isBefore(earliestEligibleDate)) {
      startDateError.value =
          'Start date cannot be earlier than ${IstTimeUtils.formatDisplayDate(earliestEligibleDate)}.';
      return;
    }
    startDate.value = normalized;
    startDateError.value = '';
  }

  String get formattedWeekdays {
    if (selectedWeekdays.isEmpty) return 'None selected';
    return selectedWeekdays
        .map((d) => weekdayOptions[d] ?? 'Day $d')
        .join(', ');
  }

  Future<void> confirmSubscription() async {
    if (isSubmitting.value) return;

    var hasError = false;
    final product = selectedProduct.value;
    if (product == null) {
      submitError.value = 'Please select an active product.';
      return;
    }

    final address = selectedAddress.value;
    if (address == null) {
      addressError.value = 'Please add and select a delivery address.';
      hasError = true;
    } else {
      addressError.value = '';
    }

    if (quantity.value <= 0) {
      quantityError.value = 'Quantity must be at least 1.';
      hasError = true;
    } else {
      quantityError.value = '';
    }

    if (selectedFrequency.value == SubscriptionPlanFrequency.selectedWeekdays &&
        selectedWeekdays.isEmpty) {
      weekdayError.value = 'Select at least one weekday.';
      hasError = true;
    } else {
      weekdayError.value = '';
    }

    final chosenStart = startDate.value;
    if (chosenStart == null) {
      startDateError.value = 'Please select a start date.';
      hasError = true;
    } else if (chosenStart.isBefore(earliestEligibleDate)) {
      startDateError.value =
          'Start date cannot be earlier than ${IstTimeUtils.formatDisplayDate(earliestEligibleDate)}.';
      hasError = true;
    } else {
      startDateError.value = '';
    }

    if (hasError) return;

    isSubmitting.value = true;
    submitError.value = null;

    try {
      final result = await _repository.createSubscription(
        productId: product.id,
        deliveryAddressId: address!.id,
        quantity: quantity.value,
        startDate: chosenStart!,
        frequency: selectedFrequency.value,
        selectedWeekdays:
            selectedFrequency.value ==
                SubscriptionPlanFrequency.selectedWeekdays
            ? selectedWeekdays.toList()
            : null,
      );
      confirmationResult.value = result;
    } on ConsumerApiException catch (e) {
      submitError.value = e.message;
    } catch (_) {
      submitError.value = 'Unable to create subscription right now.';
    } finally {
      isSubmitting.value = false;
    }
  }

  void done() {
    confirmationResult.value = null;
    Get.back();
  }
}
