import '../../deliveries/models/admin_delivery_model.dart';

/// Formats INR values consistently across Admin Reports & Analytics.
String formatReportInr(double amount) {
  if (amount == amount.roundToDouble()) {
    return '₹${amount.toInt()}';
  }
  return '₹${amount.toStringAsFixed(2)}';
}

/// Formats numeric demand quantities without trailing `.0`.
String formatReportNumber(double value) {
  if (value == value.roundToDouble()) {
    return value.toInt().toString();
  }
  return value.toStringAsFixed(1);
}

/// Date range presets supported by Admin Reports & Analytics.
enum AdminReportDatePreset {
  today('Today'),
  yesterday('Yesterday'),
  last7Days('Last 7 Days'),
  last30Days('Last 30 Days'),
  customRange('Custom Date Range');

  const AdminReportDatePreset(this.label);

  final String label;
}

/// Primary report view tabs in Reports & Analytics.
enum AdminReportTab {
  revenue('Revenue Analytics'),
  delivery('Delivery Performance'),
  demand('Product Demand'),
  notDelivered('Not-Delivered Report');

  const AdminReportTab(this.label);

  final String label;
}

/// Sort choices for the Product Demand Report table.
enum AdminProductReportSort {
  quantityHighLow('Quantity: High to Low'),
  quantityLowHigh('Quantity: Low to High'),
  nameAsc('Product: A–Z');

  const AdminProductReportSort(this.label);

  final String label;
}

/// Daily revenue sample data point for trend chart and table.
class AdminDailyRevenuePoint {
  const AdminDailyRevenuePoint({
    required this.dateLabel,
    required this.shortLabel,
    required this.walletRechargeInr,
    required this.deliveryCollectionsInr,
    required this.discountsAppliedInr,
  });

  final String dateLabel;
  final String shortLabel;
  final double walletRechargeInr;
  final double deliveryCollectionsInr;
  final double discountsAppliedInr;

  double get netRevenueInr =>
      (walletRechargeInr + deliveryCollectionsInr - discountsAppliedInr).clamp(
        0,
        double.infinity,
      );
}

/// Daily delivery volume & success point for trend chart.
class AdminDailyDeliveryPoint {
  const AdminDailyDeliveryPoint({
    required this.dateLabel,
    required this.shortLabel,
    required this.deliveredStops,
    required this.pendingStops,
    required this.notDeliveredStops,
  });

  final String dateLabel;
  final String shortLabel;
  final int deliveredStops;
  final int pendingStops;
  final int notDeliveredStops;

  int get totalStops => deliveredStops + pendingStops + notDeliveredStops;

  double get successRate =>
      totalStops == 0 ? 0.0 : (deliveredStops / totalStops) * 100.0;
}

/// Route-wise delivery performance table row.
class AdminRouteDeliveryReportRow {
  const AdminRouteDeliveryReportRow({
    required this.routeId,
    required this.routeName,
    required this.riderName,
    required this.deliveredStops,
    required this.pendingStops,
    required this.notDeliveredStops,
  });

  final String routeId;
  final String routeName;
  final String riderName;
  final int deliveredStops;
  final int pendingStops;
  final int notDeliveredStops;

  int get totalStops => deliveredStops + pendingStops + notDeliveredStops;

  double get successRate =>
      totalStops == 0 ? 0.0 : (deliveredStops / totalStops) * 100.0;
}

/// Rider-wise delivery performance table row.
class AdminRiderDeliveryReportRow {
  const AdminRiderDeliveryReportRow({
    required this.riderId,
    required this.riderName,
    required this.area,
    required this.deliveredStops,
    required this.pendingStops,
    required this.notDeliveredStops,
  });

  final String riderId;
  final String riderName;
  final String area;
  final int deliveredStops;
  final int pendingStops;
  final int notDeliveredStops;

  int get totalStops => deliveredStops + pendingStops + notDeliveredStops;

  double get successRate =>
      totalStops == 0 ? 0.0 : (deliveredStops / totalStops) * 100.0;
}

/// Product-wise demand report row preserving measurement units cleanly.
class AdminProductDemandReportRow {
  const AdminProductDemandReportRow({
    required this.productName,
    required this.category,
    required this.unit,
    required this.quantityDemanded,
    required this.sampleOrderCount,
  });

  final String productName;
  final String category;
  final String unit;
  final double quantityDemanded;
  final int sampleOrderCount;
}

/// Detailed fictional not-delivered incident record.
class AdminNotDeliveredReportRow {
  const AdminNotDeliveredReportRow({
    required this.id,
    required this.customerName,
    required this.deliveryAddress,
    required this.riderName,
    required this.routeName,
    required this.productAndQty,
    required this.deliveryDate,
    required this.reason,
  });

  final String id;
  final String customerName;
  final String deliveryAddress;
  final String riderName;
  final String routeName;
  final String productAndQty;
  final String deliveryDate;
  final AdminNotDeliveredReason reason;
}

/// Internally consistent dummy report bundle for a selected reporting period.
class AdminReportDataset {
  const AdminReportDataset({
    required this.periodLabel,
    required this.fileSlug,
    required this.dailyRevenue,
    required this.dailyDeliveries,
    required this.routePerformance,
    required this.riderPerformance,
    required this.productDemand,
    required this.notDeliveredRecords,
    required this.totalWalletTransactions,
  });

  final String periodLabel;
  final String fileSlug;
  final List<AdminDailyRevenuePoint> dailyRevenue;
  final List<AdminDailyDeliveryPoint> dailyDeliveries;
  final List<AdminRouteDeliveryReportRow> routePerformance;
  final List<AdminRiderDeliveryReportRow> riderPerformance;
  final List<AdminProductDemandReportRow> productDemand;
  final List<AdminNotDeliveredReportRow> notDeliveredRecords;
  final int totalWalletTransactions;

  double get walletRechargeTotal => dailyRevenue.fold<double>(
    0,
    (sum, point) => sum + point.walletRechargeInr,
  );

  double get deliveryCollectionsTotal => dailyRevenue.fold<double>(
    0,
    (sum, point) => sum + point.deliveryCollectionsInr,
  );

  double get discountsAppliedTotal => dailyRevenue.fold<double>(
    0,
    (sum, point) => sum + point.discountsAppliedInr,
  );

  double get totalRevenueInr => dailyRevenue.fold<double>(
    0,
    (sum, point) => sum + point.netRevenueInr,
  );

  int get totalDeliveries =>
      dailyDeliveries.fold<int>(0, (sum, d) => sum + d.totalStops);

  int get deliveredCount =>
      dailyDeliveries.fold<int>(0, (sum, d) => sum + d.deliveredStops);

  int get pendingCount =>
      dailyDeliveries.fold<int>(0, (sum, d) => sum + d.pendingStops);

  int get notDeliveredCount =>
      dailyDeliveries.fold<int>(0, (sum, d) => sum + d.notDeliveredStops);

  double get deliverySuccessRate =>
      totalDeliveries == 0 ? 0.0 : (deliveredCount / totalDeliveries) * 100.0;
}
