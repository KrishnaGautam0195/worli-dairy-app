import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../models/subscription_presentation_item.dart';

class ConsumerPauseSubscriptionController extends GetxController {
  late final SubscriptionPresentationItem subscription;

  final Rxn<DateTime> fromDate = Rxn<DateTime>();
  final Rxn<DateTime> toDate = Rxn<DateTime>();
  final RxString dateRangeError = ''.obs;
  final RxBool isConfirmed = false.obs;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is SubscriptionPresentationItem) {
      subscription = args;
    } else {
      subscription = SubscriptionPresentationItem.neutralPlaceholder;
    }
  }

  Future<void> pickFromDate(BuildContext context) async {
    final today = DateUtils.dateOnly(DateTime.now());
    final initial = fromDate.value ?? today;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(today) ? today : initial,
      firstDate: today,
      lastDate: today.add(const Duration(days: 365)),
    );
    if (picked != null) {
      setFromDate(picked);
    }
  }

  Future<void> pickToDate(BuildContext context) async {
    final today = DateUtils.dateOnly(DateTime.now());
    final initial = toDate.value ?? fromDate.value ?? today;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(today) ? today : initial,
      firstDate: today,
      lastDate: today.add(const Duration(days: 365)),
    );
    if (picked != null) {
      setToDate(picked);
    }
  }

  void setFromDate(DateTime date) {
    fromDate.value = DateUtils.dateOnly(date);
    _validateDatesIfComplete();
  }

  void setToDate(DateTime date) {
    toDate.value = DateUtils.dateOnly(date);
    _validateDatesIfComplete();
  }

  void _validateDatesIfComplete() {
    if (fromDate.value != null && toDate.value != null) {
      if (toDate.value!.isBefore(fromDate.value!)) {
        dateRangeError.value = 'End date cannot be before start date.';
      } else {
        dateRangeError.value = '';
      }
    } else {
      dateRangeError.value = '';
    }
  }

  String formatDate(DateTime? date, {String fallback = 'Not selected'}) {
    if (date == null) return fallback;
    return DateFormat('dd MMM yyyy').format(date);
  }

  void cancel() => Get.back();

  void confirmPause() {
    if (fromDate.value == null || toDate.value == null) {
      dateRangeError.value = 'Please select both From Date and To Date.';
      return;
    }
    if (toDate.value!.isBefore(fromDate.value!)) {
      dateRangeError.value = 'End date cannot be before start date.';
      return;
    }

    dateRangeError.value = '';
    isConfirmed.value = true;
  }

  void done() {
    isConfirmed.value = false;
    Get.back();
  }
}
