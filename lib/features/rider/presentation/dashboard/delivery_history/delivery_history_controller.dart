import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../models/rider_delivery_history_item.dart';
import '../../widgets/rider_delivery_history_widgets.dart';
import '../dashboard_controller.dart';

class RiderDeliveryHistoryController extends GetxController {
  final Rx<RiderHistoryDateFilter> selectedFilter =
      RiderHistoryDateFilter.today.obs;
  final RxnString customRangeLabel = RxnString();
  final RxBool showEmptyState = false.obs;

  List<RiderDeliveryHistoryItem> get records =>
      RiderDeliveryHistoryItem.sampleRecords;

  Future<void> onFilterSelected(
    BuildContext context,
    RiderHistoryDateFilter filter,
  ) async {
    selectedFilter.value = filter;
    if (filter != RiderHistoryDateFilter.customRange) {
      return;
    }

    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 1),
      initialDateRange: DateTimeRange(
        start: now.subtract(const Duration(days: 6)),
        end: now,
      ),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: AppColors.surface,
              surface: AppColors.surface,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );

    if (picked != null) {
      final formatter = DateFormat('dd MMM');
      customRangeLabel.value =
          '${formatter.format(picked.start)} – ${formatter.format(picked.end)}';
    } else {
      customRangeLabel.value ??= 'Custom date range preview';
    }
  }

  void toggleEmptyState() {
    showEmptyState.value = !showEmptyState.value;
  }

  void openRecordDetails(RiderDeliveryHistoryItem record) {
    Get.bottomSheet<void>(
      RiderDeliveryRecordDetailsSheet(
        record: record,
        onClose: () => Get.back<void>(),
      ),
      isScrollControlled: true,
    );
  }

  void returnToDashboard() {
    if (Get.isRegistered<RiderDashboardController>()) {
      Get.find<RiderDashboardController>().changeTab(0);
    } else {
      Get.back<void>();
    }
  }
}
