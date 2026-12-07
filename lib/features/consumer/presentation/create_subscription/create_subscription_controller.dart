import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../models/product_sample_item.dart';
import '../../models/subscription_presentation_item.dart';
import '../dashboard/products/products_controller.dart';

class ConsumerCreateSubscriptionController extends GetxController {
  static const List<String> weekdayOptions = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  final List<ProductSampleItem> products =
      ConsumerProductsController.sampleProducts;

  late final Rx<ProductSampleItem> selectedProduct;
  final RxInt quantity = 1.obs;
  final Rx<SubscriptionFrequency> selectedFrequency =
      SubscriptionFrequency.daily.obs;
  final RxList<String> selectedWeekdays = <String>[].obs;
  final Rxn<DateTime> startDate = Rxn<DateTime>();

  final RxString quantityError = ''.obs;
  final RxString weekdayError = ''.obs;
  final RxString startDateError = ''.obs;
  final RxBool isConfirmed = false.obs;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is ProductSampleItem) {
      selectedProduct = args.obs;
    } else {
      selectedProduct = products.first.obs;
    }
  }

  void selectProduct(ProductSampleItem product) {
    selectedProduct.value = product;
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

  void selectFrequency(SubscriptionFrequency frequency) {
    selectedFrequency.value = frequency;
    if (frequency != SubscriptionFrequency.selectedWeekdays) {
      weekdayError.value = '';
    }
  }

  void toggleWeekday(String day) {
    if (selectedWeekdays.contains(day)) {
      selectedWeekdays.remove(day);
    } else {
      selectedWeekdays.add(day);
    }
    if (selectedWeekdays.isNotEmpty) {
      weekdayError.value = '';
    }
  }

  Future<void> pickStartDate(BuildContext context) async {
    final today = DateUtils.dateOnly(DateTime.now());
    final initial = startDate.value ?? today;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(today) ? today : initial,
      firstDate: today,
      lastDate: today.add(const Duration(days: 365)),
    );
    if (picked != null) {
      setStartDate(picked);
    }
  }

  void setStartDate(DateTime date) {
    final today = DateUtils.dateOnly(DateTime.now());
    final normalized = DateUtils.dateOnly(date);
    if (normalized.isBefore(today)) {
      startDateError.value = 'Start date cannot be in the past.';
      return;
    }
    startDate.value = normalized;
    startDateError.value = '';
  }

  String get formattedStartDate {
    final date = startDate.value;
    if (date == null) return 'Not selected';
    return DateFormat('dd MMM yyyy').format(date);
  }

  String get formattedWeekdays {
    if (selectedWeekdays.isEmpty) return 'None selected';
    final ordered = weekdayOptions
        .where((day) => selectedWeekdays.contains(day))
        .toList();
    return ordered.join(', ');
  }

  void submitSubscriptionPreview() {
    var hasError = false;

    if (quantity.value <= 0) {
      quantityError.value = 'Quantity must be at least 1.';
      hasError = true;
    } else {
      quantityError.value = '';
    }

    if (selectedFrequency.value == SubscriptionFrequency.selectedWeekdays &&
        selectedWeekdays.isEmpty) {
      weekdayError.value = 'Please select at least one weekday.';
      hasError = true;
    } else {
      weekdayError.value = '';
    }

    final today = DateUtils.dateOnly(DateTime.now());
    if (startDate.value == null) {
      startDateError.value = 'Please select a start date.';
      hasError = true;
    } else if (startDate.value!.isBefore(today)) {
      startDateError.value = 'Start date cannot be in the past.';
      hasError = true;
    } else {
      startDateError.value = '';
    }

    if (hasError) return;
    isConfirmed.value = true;
  }

  void resetConfirmation() {
    isConfirmed.value = false;
    Get.back();
  }
}
