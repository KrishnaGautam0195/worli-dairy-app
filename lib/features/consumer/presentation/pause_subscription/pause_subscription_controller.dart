import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/consumer_repository.dart';
import '../../models/consumer_models.dart';

class ConsumerPauseSubscriptionController extends GetxController {
  ConsumerPauseSubscriptionController({ConsumerRepository? repository})
    : _repositoryOverride = repository;

  final ConsumerRepository? _repositoryOverride;
  ConsumerRepository get _repository =>
      _repositoryOverride ?? ConsumerRepositoryResolver.resolve();

  final Rxn<ConsumerSubscription> subscription = Rxn<ConsumerSubscription>();
  final Rxn<DateTime> fromDate = Rxn<DateTime>();
  final Rxn<DateTime> toDate = Rxn<DateTime>();
  final Rx<BusinessCutoffSettings> cutoffSettings =
      const BusinessCutoffSettings().obs;

  final RxBool isSubmitting = false.obs;
  final RxString dateRangeError = ''.obs;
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
    final minDate = earliestEligibleDate;
    fromDate.value ??= minDate;
    toDate.value ??= minDate.add(const Duration(days: 2));
  }

  DateTime get earliestEligibleDate => IstTimeUtils.earliestEligibleDate(
    cutoffHour: cutoffSettings.value.cutoffHour,
    cutoffMinute: cutoffSettings.value.cutoffMinute,
  );

  String get cutoffExplanation => IstTimeUtils.cutoffExplanation(
    cutoffHour: cutoffSettings.value.cutoffHour,
    cutoffMinute: cutoffSettings.value.cutoffMinute,
  );

  Future<void> pickFromDate(BuildContext context) async {
    final minDate = earliestEligibleDate;
    final initial = fromDate.value ?? minDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(minDate) ? minDate : initial,
      firstDate: minDate,
      lastDate: minDate.add(const Duration(days: 365)),
    );
    if (picked != null) {
      setFromDate(picked);
    }
  }

  Future<void> pickToDate(BuildContext context) async {
    final minDate = earliestEligibleDate;
    final initial = toDate.value ?? fromDate.value ?? minDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(minDate) ? minDate : initial,
      firstDate: minDate,
      lastDate: minDate.add(const Duration(days: 365)),
    );
    if (picked != null) {
      setToDate(picked);
    }
  }

  void setFromDate(DateTime date) {
    fromDate.value = DateTime(date.year, date.month, date.day);
    _validateDatesIfComplete();
  }

  void setToDate(DateTime date) {
    toDate.value = DateTime(date.year, date.month, date.day);
    _validateDatesIfComplete();
  }

  void _validateDatesIfComplete() {
    final start = fromDate.value;
    final end = toDate.value;
    if (start != null && start.isBefore(earliestEligibleDate)) {
      dateRangeError.value =
          'Start date cannot be earlier than ${IstTimeUtils.formatDisplayDate(earliestEligibleDate)}.';
      return;
    }
    if (start != null && end != null && end.isBefore(start)) {
      dateRangeError.value = 'End date cannot be before start date.';
      return;
    }
    dateRangeError.value = '';
  }

  String formatDate(DateTime? date, {String fallback = 'Not selected'}) {
    return IstTimeUtils.formatDisplayDate(date, fallback: fallback);
  }

  void cancel() => Get.back();

  Future<void> confirmPause() async {
    if (isSubmitting.value) return;
    final sub = subscription.value;
    if (sub == null) {
      submitError.value = 'Subscription reference is missing.';
      return;
    }

    final start = fromDate.value;
    final end = toDate.value;
    if (start == null || end == null) {
      dateRangeError.value = 'Please select both Start Date and End Date.';
      return;
    }
    if (start.isBefore(earliestEligibleDate)) {
      dateRangeError.value =
          'Start date cannot be earlier than ${IstTimeUtils.formatDisplayDate(earliestEligibleDate)}.';
      return;
    }
    if (end.isBefore(start)) {
      dateRangeError.value = 'End date cannot be before start date.';
      return;
    }

    dateRangeError.value = '';
    submitError.value = null;
    isSubmitting.value = true;

    try {
      final res = await _repository.pauseSubscription(
        subscriptionId: sub.id,
        startDate: start,
        endDate: end,
      );
      confirmationResult.value = res;
    } on ConsumerApiException catch (e) {
      submitError.value = e.message;
    } catch (_) {
      submitError.value = 'Unable to pause subscription right now.';
    } finally {
      isSubmitting.value = false;
    }
  }

  void done() {
    confirmationResult.value = null;
    Get.back();
  }
}
