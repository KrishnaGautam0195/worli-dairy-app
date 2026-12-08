import '../../../models/admin_dashboard_models.dart';

/// Formats a numeric demand quantity cleanly without trailing `.0`.
String formatDemandNumber(double value) {
  if (value == value.roundToDouble()) {
    return value.toInt().toString();
  }
  return value.toStringAsFixed(1);
}

/// Formats a demand quantity together with its measurement unit.
String formatDemandWithUnit(double value, String unit) {
  return '${formatDemandNumber(value)} $unit';
}

/// Aggregates quantities strictly grouped by unit so L, kg, and pcs are never mixed.
Map<String, double> groupDemandQuantitiesByUnit(
  Iterable<AdminDemandProductItem> items, {
  required double Function(AdminDemandProductItem item) selector,
}) {
  final totals = <String, double>{};
  for (final item in items) {
    final qty = selector(item);
    totals[item.unit] = (totals[item.unit] ?? 0) + qty;
  }
  return totals;
}

/// Formats a unit-grouped map into readable distinct totals (e.g. `240 L • 63 kg • 45 pcs`).
String formatUnitTotalsSummary(Map<String, double> unitTotals) {
  if (unitTotals.isEmpty) return '0';
  return unitTotals.entries
      .map((entry) => formatDemandWithUnit(entry.value, entry.key))
      .join(' • ');
}

/// Sort choices for the Product-Wise Demand Sheet.
enum AdminDemandSortOption {
  nameAsc('Product: A to Z'),
  nameDesc('Product: Z to A'),
  quantityHighLow('Final Demand: High to Low'),
  quantityLowHigh('Final Demand: Low to High');

  const AdminDemandSortOption(this.label);

  final String label;
}

/// Fictional customer-level contribution inside a product's demand details.
class AdminDemandCustomerLine {
  const AdminDemandCustomerLine({
    required this.customerId,
    required this.customerName,
    required this.subscriptionQty,
    required this.addOnQty,
    required this.adjustmentQty,
    this.adjustmentReason,
  });

  final String customerId;
  final String customerName;
  final double subscriptionQty;
  final double addOnQty;
  final double adjustmentQty;
  final String? adjustmentReason;

  double get netQuantity =>
      (subscriptionQty + addOnQty + adjustmentQty).clamp(0, double.infinity);
}

/// Single product demand row for a delivery date sheet.
class AdminDemandProductItem {
  const AdminDemandProductItem({
    required this.id,
    required this.productName,
    required this.category,
    required this.unit,
    required this.subscriptionQuantity,
    required this.addOnQuantity,
    required this.adjustmentsQuantity,
    required this.packingNote,
    required this.customerBreakdown,
  });

  final String id;
  final String productName;
  final String category;
  final String unit;
  final double subscriptionQuantity;
  final double addOnQuantity;
  final double adjustmentsQuantity;
  final String packingNote;
  final List<AdminDemandCustomerLine> customerBreakdown;

  /// Consistent net required quantity: subscription + add-ons + adjustments.
  double get finalQuantity =>
      (subscriptionQuantity + addOnQuantity + adjustmentsQuantity).clamp(
        0,
        double.infinity,
      );

  /// Positive magnitude of skipped/paused reductions for display summaries.
  double get skipsAndPausesMagnitude =>
      adjustmentsQuantity < 0 ? -adjustmentsQuantity : 0.0;

  AdminDemandProductItem copyWith({
    double? subscriptionQuantity,
    double? addOnQuantity,
    double? adjustmentsQuantity,
    String? packingNote,
  }) {
    return AdminDemandProductItem(
      id: id,
      productName: productName,
      category: category,
      unit: unit,
      subscriptionQuantity: subscriptionQuantity ?? this.subscriptionQuantity,
      addOnQuantity: addOnQuantity ?? this.addOnQuantity,
      adjustmentsQuantity: adjustmentsQuantity ?? this.adjustmentsQuantity,
      packingNote: packingNote ?? this.packingNote,
      customerBreakdown: customerBreakdown,
    );
  }
}

/// Complete dummy demand sheet snapshot for a selected delivery date.
class AdminDemandSheetSnapshot {
  const AdminDemandSheetSnapshot({
    required this.id,
    required this.dateLabel,
    required this.fileDateSlug,
    required this.status,
    required this.lockTimestampIstLabel,
    required this.cutoffReminderText,
    required this.activeCustomerSubscriptionsCount,
    required this.oneTimeAddOnOrdersCount,
    required this.items,
  });

  final String id;
  final String dateLabel;
  final String fileDateSlug;
  final AdminDemandStatus status;
  final String lockTimestampIstLabel;
  final String cutoffReminderText;
  final int activeCustomerSubscriptionsCount;
  final int oneTimeAddOnOrdersCount;
  final List<AdminDemandProductItem> items;

  AdminDemandSheetSnapshot copyWith({
    AdminDemandStatus? status,
    String? lockTimestampIstLabel,
    List<AdminDemandProductItem>? items,
  }) {
    return AdminDemandSheetSnapshot(
      id: id,
      dateLabel: dateLabel,
      fileDateSlug: fileDateSlug,
      status: status ?? this.status,
      lockTimestampIstLabel:
          lockTimestampIstLabel ?? this.lockTimestampIstLabel,
      cutoffReminderText: cutoffReminderText,
      activeCustomerSubscriptionsCount: activeCustomerSubscriptionsCount,
      oneTimeAddOnOrdersCount: oneTimeAddOnOrdersCount,
      items: items ?? this.items,
    );
  }
}

/// Builds an RFC-4180 CSV export string from the currently displayed demand rows.
String buildDemandSheetCsv({
  required AdminDemandSheetSnapshot sheet,
  required List<AdminDemandProductItem> rows,
}) {
  String escapeCell(String raw) {
    final escaped = raw.replaceAll('"', '""');
    return '"$escaped"';
  }

  final buffer = StringBuffer()
    ..writeln(
      'Delivery Date,Sheet Status,Product Name,Category,Unit,Subscription Quantity,One-Time Add-on Quantity,Adjustments / Skips,Final Demand,Packing Notes',
    );

  for (final item in rows) {
    buffer.writeln(
      [
        escapeCell(sheet.fileDateSlug),
        escapeCell(sheet.status.label),
        escapeCell(item.productName),
        escapeCell(item.category),
        escapeCell(item.unit),
        formatDemandNumber(item.subscriptionQuantity),
        formatDemandNumber(item.addOnQuantity),
        formatDemandNumber(item.adjustmentsQuantity),
        formatDemandNumber(item.finalQuantity),
        escapeCell(item.packingNote),
      ].join(','),
    );
  }

  return buffer.toString();
}
