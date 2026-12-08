import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/font_sizes.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../../../core/widgets/base_text.dart';
import '../models/admin_report_model.dart';

String _csvCell(String raw) => '"${raw.replaceAll('"', '""')}"';

/// Builds CSV text for the Daily Revenue Report.
String buildRevenueReportCsv(AdminReportDataset dataset) {
  final b = StringBuffer()
    ..writeln(
      'Date,Wallet Recharge (INR),Delivery Collections (INR),Discounts Applied (INR),Net Sample Revenue (INR)',
    );
  for (final row in dataset.dailyRevenue) {
    b.writeln(
      [
        _csvCell(row.dateLabel),
        row.walletRechargeInr.toStringAsFixed(2),
        row.deliveryCollectionsInr.toStringAsFixed(2),
        row.discountsAppliedInr.toStringAsFixed(2),
        row.netRevenueInr.toStringAsFixed(2),
      ].join(','),
    );
  }
  return b.toString();
}

/// Builds CSV text for the Delivery Performance Report (Daily, Route, and Rider summaries).
String buildDeliveryPerformanceReportCsv(AdminReportDataset dataset) {
  final b = StringBuffer()
    ..writeln(
      'Scope,Name / Date,Assigned Rider / Area,Total Stops,Delivered,Pending,Not Delivered,Success Rate (%)',
    );

  for (final d in dataset.dailyDeliveries) {
    b.writeln(
      [
        'Daily',
        _csvCell(d.dateLabel),
        '-',
        d.totalStops,
        d.deliveredStops,
        d.pendingStops,
        d.notDeliveredStops,
        d.successRate.toStringAsFixed(1),
      ].join(','),
    );
  }

  for (final r in dataset.routePerformance) {
    b.writeln(
      [
        'Route',
        _csvCell('${r.routeId} ${r.routeName}'),
        _csvCell(r.riderName),
        r.totalStops,
        r.deliveredStops,
        r.pendingStops,
        r.notDeliveredStops,
        r.successRate.toStringAsFixed(1),
      ].join(','),
    );
  }

  for (final r in dataset.riderPerformance) {
    b.writeln(
      [
        'Rider',
        _csvCell('${r.riderId} ${r.riderName}'),
        _csvCell(r.area),
        r.totalStops,
        r.deliveredStops,
        r.pendingStops,
        r.notDeliveredStops,
        r.successRate.toStringAsFixed(1),
      ].join(','),
    );
  }
  return b.toString();
}

/// Builds CSV text for the Product Demand Report.
String buildProductDemandReportCsv(
  AdminReportDataset dataset,
  List<AdminProductDemandReportRow> rows,
) {
  final b = StringBuffer()
    ..writeln(
      'Reporting Period,Product Name,Category,Quantity Demanded,Unit,Sample Order Count',
    );
  for (final row in rows) {
    b.writeln(
      [
        _csvCell(dataset.periodLabel),
        _csvCell(row.productName),
        _csvCell(row.category),
        formatReportNumber(row.quantityDemanded),
        _csvCell(row.unit),
        row.sampleOrderCount,
      ].join(','),
    );
  }
  return b.toString();
}

/// Builds CSV text for the currently filtered Not-Delivered Report rows.
String buildNotDeliveredReportCsv(List<AdminNotDeliveredReportRow> rows) {
  final b = StringBuffer()
    ..writeln(
      'Customer Name,Delivery Address,Rider,Route,Product and Quantity,Delivery Date,Not-Delivered Reason',
    );
  for (final row in rows) {
    b.writeln(
      [
        _csvCell(row.customerName),
        _csvCell(row.deliveryAddress),
        _csvCell(row.riderName),
        _csvCell(row.routeName),
        _csvCell(row.productAndQty),
        _csvCell(row.deliveryDate),
        _csvCell(row.reason.label),
      ].join(','),
    );
  }
  return b.toString();
}

/// Shows an Admin-local CSV export preview & clipboard copy dialog.
Future<void> showReportCsvExportDialog({
  required BuildContext context,
  required String reportTitle,
  required String filename,
  required String csvContent,
}) async {
  await showDialog<void>(
    context: context,
    builder: (dialogContext) => Dialog(
      key: const Key('admin_report_csv_dialog'),
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 700, maxHeight: 560),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        BaseText(
                          value: '$reportTitle — CSV Export',
                          showTranslation: false,
                          style: boldTextStyle(
                            fontSize: fontSize18,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        BaseText(
                          value: 'Filename: $filename (Local sample data)',
                          showTranslation: false,
                          style: regularTextStyle(
                            fontSize: fontSize12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: SingleChildScrollView(
                    child: SelectableText(
                      csvContent,
                      style: regularTextStyle(
                        fontSize: fontSize12,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    child: BaseText(
                      value: 'Close',
                      showTranslation: false,
                      style: mediumTextStyle(
                        fontSize: fontSize13,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  AppButton(
                    key: const Key('admin_report_copy_csv_btn'),
                    text: 'Copy CSV',
                    leadingIcon: const Icon(
                      Icons.copy_rounded,
                      size: 16,
                      color: AppColors.surface,
                    ),
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: csvContent));
                      if (!dialogContext.mounted) return;
                      Navigator.of(dialogContext).pop();
                      ScaffoldMessenger.maybeOf(context)
                        ?..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(
                            content: Text('Copied $filename to clipboard.'),
                            backgroundColor: AppColors.primary,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                    },
                    height: 42,
                    borderRadius: 12,
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
