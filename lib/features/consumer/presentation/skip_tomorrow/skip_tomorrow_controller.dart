import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/consumer_repository.dart';
import '../../models/consumer_models.dart';

class ConsumerSkipTomorrowController extends GetxController {
  ConsumerSkipTomorrowController({ConsumerRepository? repository})
    : _repositoryOverride = repository;

  final ConsumerRepository? _repositoryOverride;
  ConsumerRepository get _repository =>
      _repositoryOverride ?? ConsumerRepositoryResolver.resolve();

  final Rxn<ConsumerSubscription> subscription = Rxn<ConsumerSubscription>();
  final Rxn<DateTime> deliveryDate = Rxn<DateTime>();
  final Rx<BusinessCutoffSettings> cutoffSettings =
      const BusinessCutoffSettings().obs;

  final RxBool isSubmitting = false.obs;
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
    }
    _initCutoff();
  }

  Future<void> _initCutoff() async {
    cutoffSettings.value = await _repository.fetchCutoffSettings();
    deliveryDate.value ??= earliestEligibleDate;
  }

  DateTime get earliestEligibleDate => IstTimeUtils.earliestEligibleDate(
    cutoffHour: cutoffSettings.value.cutoffHour,
    cutoffMinute: cutoffSettings.value.cutoffMinute,
  );

  String get cutoffExplanation => IstTimeUtils.cutoffExplanation(
    cutoffHour: cutoffSettings.value.cutoffHour,
    cutoffMinute: cutoffSettings.value.cutoffMinute,
  );

  Future<void> pickDeliveryDate(BuildContext context) async {
    final minDate = earliestEligibleDate;
    final current = deliveryDate.value ?? minDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: current.isBefore(minDate) ? minDate : current,
      firstDate: minDate,
      lastDate: minDate.add(const Duration(days: 90)),
    );
    if (picked != null) {
      setDeliveryDate(picked);
    }
  }

  void setDeliveryDate(DateTime date) {
    final normalized = DateTime(date.year, date.month, date.day);
    if (normalized.isBefore(earliestEligibleDate)) {
      dateError.value =
          'Skip date cannot be earlier than ${IstTimeUtils.formatDisplayDate(earliestEligibleDate)}.';
      return;
    }
    deliveryDate.value = normalized;
    dateError.value = '';
  }

  void cancel() => Get.back();

  Future<void> confirmSkip() async {
    if (isSubmitting.value) return;
    final sub = subscription.value;
    if (sub == null) {
      submitError.value = 'Subscription reference is missing.';
      return;
    }

    final chosen = deliveryDate.value ?? earliestEligibleDate;
    if (chosen.isBefore(earliestEligibleDate)) {
      dateError.value =
          'Skip date cannot be earlier than ${IstTimeUtils.formatDisplayDate(earliestEligibleDate)}.';
      return;
    }

    dateError.value = '';
    submitError.value = null;
    isSubmitting.value = true;

    try {
      final res = await _repository.skipSubscriptionDelivery(
        subscriptionId: sub.id,
        deliveryDate: chosen,
      );
      confirmationResult.value = res;
    } on ConsumerApiException catch (e) {
      submitError.value = e.message;
    } catch (_) {
      submitError.value = 'Unable to skip delivery date right now.';
    } finally {
      isSubmitting.value = false;
    }
  }

  void done() {
    confirmationResult.value = null;
    Get.back();
  }
}
