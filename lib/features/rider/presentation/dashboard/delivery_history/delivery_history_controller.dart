import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../data/rider_repository.dart';
import '../../../models/rider_delivery_history_item.dart';
import '../../../models/rider_models.dart';
import '../../widgets/rider_delivery_history_widgets.dart';
import '../dashboard_controller.dart';

class RiderDeliveryHistoryController extends GetxController {
  RiderDeliveryHistoryController({RiderRepository? repository})
    : _injectedRepository = repository;

  final RiderRepository? _injectedRepository;

  RiderRepository get _repository =>
      _injectedRepository ?? RiderRepositoryResolver.resolve();

  final Rx<RiderHistoryDateFilter> selectedFilter =
      RiderHistoryDateFilter.today.obs;
  final Rxn<DateTimeRange> customRange = Rxn<DateTimeRange>();
  final RxList<RiderHistoryEntry> records = <RiderHistoryEntry>[].obs;
  final RxBool isLoading = true.obs;
  final RxnString errorMessage = RxnString();

  String? get customRangeLabel {
    final range = customRange.value;
    if (range == null) return null;
    final formatter = DateFormat('dd MMM');
    return '${formatter.format(range.start)} – ${formatter.format(range.end)}';
  }

  int get totalCount => records.length;
  int get deliveredCount =>
      records.where((r) => r.outcome == RiderDeliveryOutcome.delivered).length;
  int get notDeliveredCount => records
      .where((r) => r.outcome == RiderDeliveryOutcome.notDelivered)
      .length;

  @override
  void onInit() {
    super.onInit();
    unawaited(loadHistory());
  }

  DateTimeRange _resolveDateRangeIst() {
    final today = RiderIstTimeUtils.todayIst();
    switch (selectedFilter.value) {
      case RiderHistoryDateFilter.today:
        return DateTimeRange(start: today, end: today);
      case RiderHistoryDateFilter.yesterday:
        final y = DateTime(today.year, today.month, today.day - 1);
        return DateTimeRange(start: y, end: y);
      case RiderHistoryDateFilter.last7Days:
        final start = DateTime(today.year, today.month, today.day - 6);
        return DateTimeRange(start: start, end: today);
      case RiderHistoryDateFilter.customRange:
        return customRange.value ??
            DateTimeRange(
              start: DateTime(today.year, today.month, today.day - 6),
              end: today,
            );
    }
  }

  Future<void> loadHistory() async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final range = _resolveDateRangeIst();
      final fetched = await _repository.fetchDeliveryHistory(
        startDateIst: range.start,
        endDateIst: range.end,
      );
      records.assignAll(fetched);
    } on RiderApiException catch (e) {
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value = 'Unable to load delivery history right now.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> onFilterSelected(
    BuildContext context,
    RiderHistoryDateFilter filter,
  ) async {
    if (filter == RiderHistoryDateFilter.customRange) {
      final today = RiderIstTimeUtils.todayIst();
      final picked = await showDateRangePicker(
        context: context,
        firstDate: DateTime(today.year - 1),
        lastDate: DateTime(today.year + 1),
        initialDateRange:
            customRange.value ??
            DateTimeRange(
              start: DateTime(today.year, today.month, today.day - 6),
              end: today,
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
        customRange.value = picked;
        selectedFilter.value = filter;
        await loadHistory();
      }
      return;
    }

    selectedFilter.value = filter;
    await loadHistory();
  }

  void openRecordDetails(RiderHistoryEntry record) {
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
