import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../../core/routes/app_routes.dart';
import '../../../models/delivery_presentation_item.dart';

class ConsumerDeliveriesController extends GetxController {
  static const List<String> sectionTabs = [
    'Upcoming',
    'History',
    'Calendar',
  ];

  /// Neutral presentation-only legend preview markers for the monthly calendar.
  static const Map<int, DeliveryStatus> legendPreviewMarkers = {
    2: DeliveryStatus.delivered,
    5: DeliveryStatus.skipped,
    8: DeliveryStatus.notDelivered,
    12: DeliveryStatus.delivered,
    15: DeliveryStatus.upcoming,
  };

  final RxInt selectedTab = 0.obs;
  final RxBool showEmptyHistoryPreview = false.obs;

  final Rx<DateTime> visibleMonth = DateTime(
    DateTime.now().year,
    DateTime.now().month,
    1,
  ).obs;
  final Rx<DateTime> selectedCalendarDate =
      DateUtils.dateOnly(DateTime.now()).obs;

  void selectTab(int index) {
    selectedTab.value = index;
  }

  void toggleEmptyHistoryPreview() {
    showEmptyHistoryPreview.value = !showEmptyHistoryPreview.value;
  }

  void previousMonth() {
    final current = visibleMonth.value;
    visibleMonth.value = DateTime(current.year, current.month - 1, 1);
  }

  void nextMonth() {
    final current = visibleMonth.value;
    visibleMonth.value = DateTime(current.year, current.month + 1, 1);
  }

  void selectCalendarDate(DateTime date) {
    selectedCalendarDate.value = DateUtils.dateOnly(date);
  }

  DeliveryStatus? get selectedDateSampleStatus {
    return legendPreviewMarkers[selectedCalendarDate.value.day];
  }

  String get formattedSelectedDate {
    return DateFormat('EEE, dd MMM yyyy').format(selectedCalendarDate.value);
  }

  void openDeliveryDetails(DeliveryPresentationItem item) {
    Get.toNamed(AppRoutes.consumerDeliveryDetails, arguments: item);
  }

  void openSelectedDateDetails() {
    final status = selectedDateSampleStatus ?? DeliveryStatus.upcoming;
    openDeliveryDetails(
      DeliveryPresentationItem(
        id: 'cal_${selectedCalendarDate.value.day}',
        dateLabel: formattedSelectedDate,
        productName: 'Product name placeholder',
        quantityLabel: 'Qty: —',
        unit: 'Unit placeholder',
        status: status,
      ),
    );
  }

  void openOneTimeAddon() {
    Get.toNamed(AppRoutes.consumerOneTimeAddon);
  }

  void openDeliveryInstructions() {
    Get.toNamed(AppRoutes.consumerDeliveryInstructions);
  }
}
