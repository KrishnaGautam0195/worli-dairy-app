import 'package:flutter/material.dart';

import '../../customers/data/dummy_admin_customers.dart';
import '../../deliveries/models/admin_delivery_model.dart';
import '../../riders/data/dummy_riders_and_routes.dart';
import '../models/admin_report_model.dart';

/// Generates consistent fictional sample datasets for any selected report date period.
class DummyAdminReportsData {
  const DummyAdminReportsData._();

  static final DateTime sampleAnchorDate = DateTime(2026, 12, 8);

  static AdminReportDataset buildForSelection({
    required AdminReportDatePreset preset,
    DateTimeRange? customRange,
  }) {
    late final DateTimeRange range;
    late final String periodLabel;

    switch (preset) {
      case AdminReportDatePreset.today:
        range = DateTimeRange(start: sampleAnchorDate, end: sampleAnchorDate);
        periodLabel = 'Today — 08 Dec 2026 (Sample Data)';
      case AdminReportDatePreset.yesterday:
        final yest = sampleAnchorDate.subtract(const Duration(days: 1));
        range = DateTimeRange(start: yest, end: yest);
        periodLabel = 'Yesterday — 07 Dec 2026 (Sample Data)';
      case AdminReportDatePreset.last7Days:
        range = DateTimeRange(
          start: sampleAnchorDate.subtract(const Duration(days: 6)),
          end: sampleAnchorDate,
        );
        periodLabel = 'Last 7 Days — 02 Dec to 08 Dec 2026 (Sample Data)';
      case AdminReportDatePreset.last30Days:
        range = DateTimeRange(
          start: sampleAnchorDate.subtract(const Duration(days: 29)),
          end: sampleAnchorDate,
        );
        periodLabel = 'Last 30 Days — 09 Nov to 08 Dec 2026 (Sample Data)';
      case AdminReportDatePreset.customRange:
        range =
            customRange ??
            DateTimeRange(
              start: sampleAnchorDate.subtract(const Duration(days: 4)),
              end: sampleAnchorDate,
            );
        periodLabel =
            'Custom Range — ${_formatDate(range.start)} to ${_formatDate(range.end)} (Sample Data)';
    }

    final daysCount =
        (range.end.difference(range.start).inDays + 1).clamp(1, 31);
    final fileSlug =
        '${_slugDate(range.start)}_to_${_slugDate(range.end)}';

    final dailyRevenue = <AdminDailyRevenuePoint>[];
    final dailyDeliveries = <AdminDailyDeliveryPoint>[];

    // Keep route/rider totals mathematically equal to the daily delivery sum.
    var routeADel = 0, routeAPend = 0, routeANotDel = 0;
    var routeBDel = 0, routeBPend = 0, routeBNotDel = 0;
    var routeCDel = 0, routeCPend = 0, routeCNotDel = 0;

    for (var i = 0; i < daysCount; i++) {
      final date = range.start.add(Duration(days: i));
      final isSampleToday =
          date.year == sampleAnchorDate.year &&
          date.month == sampleAnchorDate.month &&
          date.day == sampleAnchorDate.day;
      final wave = (date.day + i) % 5;

      // Revenue per day (fictional sample amounts)
      final recharge = 16500.0 + (wave * 1850.0);
      final collections = 11800.0 + (wave * 950.0);
      final discounts = 950.0 + (wave * 180.0);

      dailyRevenue.add(
        AdminDailyRevenuePoint(
          dateLabel: _formatDate(date),
          shortLabel: '${date.day}/${date.month}',
          walletRechargeInr: recharge,
          deliveryCollectionsInr: collections,
          discountsAppliedInr: discounts,
        ),
      );

      // Delivery stops per route per day (3 active routes reusing Module 5 names)
      final aDel = isSampleToday ? 6 : 8 + (wave % 3);
      final aPend = isSampleToday ? 3 : 0;
      final aNd = isSampleToday ? 1 : (wave == 2 ? 1 : 0);

      final bDel = isSampleToday ? 7 : 7 + ((wave + 1) % 3);
      final bPend = isSampleToday ? 2 : 0;
      final bNd = isSampleToday ? 1 : (wave == 4 ? 1 : 0);

      final cDel = isSampleToday ? 6 : 7 + (wave % 2);
      final cPend = isSampleToday ? 2 : 0;
      final cNd = isSampleToday ? 1 : (wave == 1 ? 1 : 0);

      routeADel += aDel;
      routeAPend += aPend;
      routeANotDel += aNd;

      routeBDel += bDel;
      routeBPend += bPend;
      routeBNotDel += bNd;

      routeCDel += cDel;
      routeCPend += cPend;
      routeCNotDel += cNd;

      dailyDeliveries.add(
        AdminDailyDeliveryPoint(
          dateLabel: _formatDate(date),
          shortLabel: '${date.day}/${date.month}',
          deliveredStops: aDel + bDel + cDel,
          pendingStops: aPend + bPend + cPend,
          notDeliveredStops: aNd + bNd + cNd,
        ),
      );
    }

    final riders = DummyRidersAndRoutes.initialRiders;
    final routePerformance = [
      AdminRouteDeliveryReportRow(
        routeId: 'WD-RTE-01',
        routeName: 'Worli Sea Face Morning Route A',
        riderName: riders[0].name,
        deliveredStops: routeADel,
        pendingStops: routeAPend,
        notDeliveredStops: routeANotDel,
      ),
      AdminRouteDeliveryReportRow(
        routeId: 'WD-RTE-02',
        routeName: 'Worli Naka & Dadar Route B',
        riderName: riders[1].name,
        deliveredStops: routeBDel,
        pendingStops: routeBPend,
        notDeliveredStops: routeBNotDel,
      ),
      AdminRouteDeliveryReportRow(
        routeId: 'WD-RTE-03',
        routeName: 'Prabhadevi & Parel Route C',
        riderName: riders[2].name,
        deliveredStops: routeCDel,
        pendingStops: routeCPend,
        notDeliveredStops: routeCNotDel,
      ),
    ];

    final riderPerformance = [
      AdminRiderDeliveryReportRow(
        riderId: riders[0].id,
        riderName: riders[0].name,
        area: riders[0].assignedArea,
        deliveredStops: routeADel,
        pendingStops: routeAPend,
        notDeliveredStops: routeANotDel,
      ),
      AdminRiderDeliveryReportRow(
        riderId: riders[1].id,
        riderName: riders[1].name,
        area: riders[1].assignedArea,
        deliveredStops: routeBDel,
        pendingStops: routeBPend,
        notDeliveredStops: routeBNotDel,
      ),
      AdminRiderDeliveryReportRow(
        riderId: riders[2].id,
        riderName: riders[2].name,
        area: riders[2].assignedArea,
        deliveredStops: routeCDel,
        pendingStops: routeCPend,
        notDeliveredStops: routeCNotDel,
      ),
    ];

    // Reuse product names and units from Module 2 & 4 scaled smoothly by days.
    final productDemand = [
      AdminProductDemandReportRow(
        productName: 'Cow Milk',
        category: 'Milk',
        unit: 'L',
        quantityDemanded: 123.0 * daysCount,
        sampleOrderCount: 168 * daysCount,
      ),
      AdminProductDemandReportRow(
        productName: 'Buffalo Milk',
        category: 'Milk',
        unit: 'L',
        quantityDemanded: 67.0 * daysCount,
        sampleOrderCount: 94 * daysCount,
      ),
      AdminProductDemandReportRow(
        productName: 'Full Cream Milk',
        category: 'Milk',
        unit: 'L',
        quantityDemanded: 50.0 * daysCount,
        sampleOrderCount: 58 * daysCount,
      ),
      AdminProductDemandReportRow(
        productName: 'Buttermilk',
        category: 'Buttermilk',
        unit: 'L',
        quantityDemanded: 30.0 * daysCount,
        sampleOrderCount: 44 * daysCount,
      ),
      AdminProductDemandReportRow(
        productName: 'Fresh Curd',
        category: 'Curd & Yogurt',
        unit: 'kg',
        quantityDemanded: 36.0 * daysCount,
        sampleOrderCount: 64 * daysCount,
      ),
      AdminProductDemandReportRow(
        productName: 'Paneer',
        category: 'Paneer',
        unit: 'kg',
        quantityDemanded: 18.0 * daysCount,
        sampleOrderCount: 72 * daysCount,
      ),
      AdminProductDemandReportRow(
        productName: 'Ghee',
        category: 'Ghee',
        unit: 'kg',
        quantityDemanded: 9.0 * daysCount,
        sampleOrderCount: 16 * daysCount,
      ),
      AdminProductDemandReportRow(
        productName: 'Malai Lassi Cup',
        category: 'Other Dairy Products',
        unit: 'pcs',
        quantityDemanded: 45.0 * daysCount,
        sampleOrderCount: 28 * daysCount,
      ),
    ];

    // Generate not-delivered records matching exact notDeliveredCount across the period!
    final notDeliveredRecords = _buildNotDeliveredRecords(
      dailyDeliveries: dailyDeliveries,
      routePerformance: routePerformance,
      aNd: routeANotDel,
      bNd: routeBNotDel,
      cNd: routeCNotDel,
    );

    return AdminReportDataset(
      periodLabel: periodLabel,
      fileSlug: fileSlug,
      dailyRevenue: dailyRevenue,
      dailyDeliveries: dailyDeliveries,
      routePerformance: routePerformance,
      riderPerformance: riderPerformance,
      productDemand: productDemand,
      notDeliveredRecords: notDeliveredRecords,
      totalWalletTransactions: 64 * daysCount,
    );
  }

  static List<AdminNotDeliveredReportRow> _buildNotDeliveredRecords({
    required List<AdminDailyDeliveryPoint> dailyDeliveries,
    required List<AdminRouteDeliveryReportRow> routePerformance,
    required int aNd,
    required int bNd,
    required int cNd,
  }) {
    final customers = DummyAdminCustomers.initialCustomers;
    const products = [
      'Cow Milk (2 × 500 ml)',
      'Buffalo Milk (1 × 1 L)',
      'Full Cream Milk (2 × 1 L)',
      'Fresh Curd (1 × 500 g)',
      'Paneer (1 × 200 g)',
    ];

    final routeQueue = <AdminRouteDeliveryReportRow>[
      for (var i = 0; i < aNd; i++) routePerformance[0],
      for (var i = 0; i < bNd; i++) routePerformance[1],
      for (var i = 0; i < cNd; i++) routePerformance[2],
    ];

    final records = <AdminNotDeliveredReportRow>[];
    var cursor = 0;

    for (var dayIdx = 0; dayIdx < dailyDeliveries.length; dayIdx++) {
      final day = dailyDeliveries[dayIdx];
      for (var k = 0; k < day.notDeliveredStops; k++) {
        final route = routeQueue[cursor % routeQueue.length];
        final customer = customers[(cursor * 3 + dayIdx) % customers.length];
        final reason = AdminNotDeliveredReason.values[
          (cursor + dayIdx) % AdminNotDeliveredReason.values.length
        ];

        records.add(
          AdminNotDeliveredReportRow(
            id: 'ND-${dayIdx + 1}-${k + 1}',
            customerName: customer.name,
            deliveryAddress: '${customer.address}, ${customer.area}',
            riderName: route.riderName,
            routeName: route.routeName,
            productAndQty: products[cursor % products.length],
            deliveryDate: day.dateLabel,
            reason: reason,
          ),
        );
        cursor++;
      }
    }

    return records;
  }

  static String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final d = date.day.toString().padLeft(2, '0');
    return '$d ${months[date.month - 1]} ${date.year}';
  }

  static String _slugDate(DateTime date) {
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '${date.year}-$m-$d';
  }
}
