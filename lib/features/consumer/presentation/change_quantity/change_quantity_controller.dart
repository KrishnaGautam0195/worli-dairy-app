import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/consumer_repository.dart';
import '../../models/consumer_models.dart';

class ConsumerChangeQuantityController extends GetxController {
  ConsumerChangeQuantityController({ConsumerRepository? repository})
    : _repositoryOverride = repository;

  final ConsumerRepository? _repositoryOverride;
  ConsumerRepository get _repository =>
      _repositoryOverride ?? ConsumerRepositoryResolver.resolve();

  final Rxn<ConsumerSubscription> subscription = Rxn<ConsumerSubscription>();
  final RxInt updatedQuantity = 1.obs;
  final Rxn<DateTime> effectiveDate = Rxn<DateTime>();
  final Rx<BusinessCutoffSettings> cutoffSettings =
      const BusinessCutoffSettings().obs;

  final RxBool isSubmitting = false.obs;
  final RxString quantityError = ''.obs;
  final RxString dateError = ''.obs;
  final RxnString submitError = RxnString();
  final Rxn<SubscriptionRpcResult> confirmationResult =
      Rxn<SubscriptionRpcResult>();

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is ConsumerSubscription) {
      subscription.value = args;
      updatedQuantity.value = args.quantity > 0 ? args.quantity : 1;
    }
    _initCutoff();
  }

  Future<void> _initCutoff() async {
    cutoffSettings.value = await _repository.fetchCutoffSettings();
    effectiveDate.value ??= earliestEligibleDate;
  }

  DateTime get earliestEligibleDate => IstTimeUtils.earliestEligibleDate(
    cutoffHour: cutoffSettings.value.cutoffHour,
    cutoffMinute: cutoffSettings.value.cutoffMinute,
  );

  String get cutoffExplanation => IstTimeUtils.cutoffExplanation(
    cutoffHour: cutoffSettings.value.cutoffHour,
    cutoffMinute: cutoffSettings.value.cutoffMinute,
  );

  void increment() {
    updatedQuantity.value++;
    quantityError.value = '';
  }

  void decrement() {
    if (updatedQuantity.value <= 1) {
      quantityError.value = 'Quantity must be at least 1.';
      return;
    }
    updatedQuantity.value--;
    quantityError.value = '';
  }

  Future<void> pickEffectiveDate(BuildContext context) async {
    final minDate = earliestEligibleDate;
    final current = effectiveDate.value ?? minDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: current.isBefore(minDate) ? minDate : current,
      firstDate: minDate,
      lastDate: minDate.add(const Duration(days: 365)),
    );
    if (picked != null) {
      setEffectiveDate(picked);
    }
  }

  void setEffectiveDate(DateTime date) {
    final normalized = DateTime(date.year, date.month, date.day);
    if (normalized.isBefore(earliestEligibleDate)) {
      dateError.value =
          'Effective date cannot be earlier than ${IstTimeUtils.formatDisplayDate(earliestEligibleDate)}.';
      return;
    }
    effectiveDate.value = normalized;
    dateError.value = '';
  }

  Future<void> confirmChange() async {
    if (isSubmitting.value) return;
    final sub = subscription.value;
    if (sub == null) {
      submitError.value = 'Subscription reference is missing.';
      return;
    }

    if (updatedQuantity.value <= 0) {
      quantityError.value = 'Quantity must be at least 1.';
      return;
    }
    final chosenDate = effectiveDate.value ?? earliestEligibleDate;
    if (chosenDate.isBefore(earliestEligibleDate)) {
      dateError.value =
          'Effective date cannot be earlier than ${IstTimeUtils.formatDisplayDate(earliestEligibleDate)}.';
      return;
    }

    quantityError.value = '';
    dateError.value = '';
    submitError.value = null;
    isSubmitting.value = true;

    try {
      final res = await _repository.changeSubscriptionQuantity(
        subscriptionId: sub.id,
        quantity: updatedQuantity.value,
        effectiveDate: chosenDate,
      );
      confirmationResult.value = res;
    } on ConsumerApiException catch (e) {
      submitError.value = e.message;
    } catch (_) {
      submitError.value = 'Unable to update subscription quantity right now.';
    } finally {
      isSubmitting.value = false;
    }
  }

  void done() {
    confirmationResult.value = null;
    Get.back();
  }
}
