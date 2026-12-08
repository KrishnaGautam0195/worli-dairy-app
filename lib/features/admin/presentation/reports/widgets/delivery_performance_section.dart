import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/font_sizes.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../../../core/widgets/base_text.dart';
import '../models/admin_report_model.dart';
import 'report_charts.dart';

/// Delivery Performance Report with daily trend chart, route-wise, and rider-wise tables.
class DeliveryPerformanceSection extends StatelessWidget {
  const DeliveryPerformanceSection({
    super.key,
    required this.dataset,
    required this.isDesktop,
    required this.onExportCsv,
  });

  final AdminReportDataset dataset;
  final bool isDesktop;
  final VoidCallback onExportCsv;

  @override
  Widget build(BuildContext context) {
    final chartPoints = dataset.dailyDeliveries
        .map(
          (d) => ReportVerticalBarPoint(
            label: d.shortLabel,
            value: d.deliveredStops.toDouble(),
            secondaryValue: d.pendingStops.toDouble(),
            tertiaryValue: d.notDeliveredStops.toDouble(),
            tooltip:
                '${d.dateLabel}: ${d.deliveredStops} delivered, ${d.pendingStops} pending, ${d.notDeliveredStops} not delivered',
          ),
        )
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 10,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BaseText(
                        value: 'Delivery Performance Report (Sample Data)',
                        showTranslation: false,
                        style: boldTextStyle(
                          fontSize: fontSize18,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      BaseText(
                        value:
                            'Consistent totals across daily trend, route performance, and rider scorecards.',
                        showTranslation: false,
                        style: regularTextStyle(
                          fontSize: fontSize12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  AppButton(
                    key: const Key('admin_report_export_delivery_btn'),
                    text: 'Export Delivery CSV',
                    leadingIcon: const Icon(
                      Icons.download_rounded,
                      size: 17,
                      color: AppColors.surface,
                    ),
                    onPressed: onExportCsv,
                    height: 42,
                    borderRadius: 12,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 10,
                children: [
                  _statBox(
                    'Total Stops',
                    '${dataset.totalDeliveries}',
                    AppColors.primary,
                  ),
                  _statBox(
                    'Delivered',
                    '${dataset.deliveredCount}',
                    AppColors.delivered,
                  ),
                  _statBox(
                    'Pending',
                    '${dataset.pendingCount}',
                    AppColors.pending,
                  ),
                  _statBox(
                    'Not Delivered',
                    '${dataset.notDeliveredCount}',
                    AppColors.notDelivered,
                  ),
                  _statBox(
                    'Delivery Success %',
                    '${dataset.deliverySuccessRate.toStringAsFixed(1)}%',
                    AppColors.delivered,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ReportVerticalTrendChart(
          title: 'Daily Delivery Trend Chart',
          subtitle: 'Stacked Delivered, Pending, and Not-Delivered stops',
          points: chartPoints,
          primaryColor: AppColors.delivered,
          primaryLegend: 'Delivered',
          secondaryColor: AppColors.pending,
          secondaryLegend: 'Pending',
          tertiaryColor: AppColors.notDelivered,
          tertiaryLegend: 'Not Delivered',
          maxValueFormatter: (val) => '${val.round()} stops',
        ),
        const SizedBox(height: 16),
        _buildPerformanceTable(
          title: 'Route-Wise Delivery Performance',
          col1Header: 'Route',
          col2Header: 'Rider',
          rows: dataset.routePerformance
              .map(
                (r) => _PerfRowData(
                  id: r.routeId,
                  primary: r.routeName,
                  secondary: r.riderName,
                  total: r.totalStops,
                  delivered: r.deliveredStops,
                  pending: r.pendingStops,
                  notDelivered: r.notDeliveredStops,
                  successRate: r.successRate,
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 16),
        _buildPerformanceTable(
          title: 'Rider-Wise Delivery Performance',
          col1Header: 'Rider',
          col2Header: 'Area',
          rows: dataset.riderPerformance
              .map(
                (r) => _PerfRowData(
                  id: r.riderId,
                  primary: r.riderName,
                  secondary: r.area,
                  total: r.totalStops,
                  delivered: r.deliveredStops,
                  pending: r.pendingStops,
                  notDelivered: r.notDeliveredStops,
                  successRate: r.successRate,
                ),
              )
              .toList(),
        ),
      ],
    );
  }

  Widget _statBox(String label, String value, Color color) {
    return Container(
      constraints: const BoxConstraints(minWidth: 145),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BaseText(
            value: label,
            showTranslation: false,
            style: regularTextStyle(
              fontSize: fontSize11,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 3),
          BaseText(
            value: value,
            showTranslation: false,
            style: boldTextStyle(fontSize: fontSize17, color: color),
          ),
        ],
      ),
    );
  }

  Widget _buildPerformanceTable({
    required String title,
    required String col1Header,
    required String col2Header,
    required List<_PerfRowData> rows,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
            child: BaseText(
              value: title,
              showTranslation: false,
              style: boldTextStyle(
                fontSize: fontSize16,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: isDesktop ? 980 : 760),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    color: AppColors.background,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        SizedBox(width: 112, child: _header('ID')),
                        SizedBox(width: 240, child: _header(col1Header)),
                        SizedBox(width: 160, child: _header(col2Header)),
                        SizedBox(
                          width: 82,
                          child: _header('Total', alignEnd: true),
                        ),
                        SizedBox(
                          width: 92,
                          child: _header('Delivered', alignEnd: true),
                        ),
                        SizedBox(
                          width: 82,
                          child: _header('Pending', alignEnd: true),
                        ),
                        SizedBox(
                          width: 98,
                          child: _header('Not Deliv.', alignEnd: true),
                        ),
                        SizedBox(
                          width: 110,
                          child: _header('Success %', alignEnd: true),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1, color: AppColors.border),
                  ...rows.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final row = entry.value;
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        border: idx == rows.length - 1
                            ? null
                            : const Border(
                                bottom: BorderSide(color: AppColors.border),
                              ),
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 112,
                            child: BaseText(
                              value: row.id,
                              showTranslation: false,
                              style: semiBoldTextStyle(
                                fontSize: fontSize12,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 240,
                            child: BaseText(
                              value: row.primary,
                              showTranslation: false,
                              style: boldTextStyle(
                                fontSize: fontSize13,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 160,
                            child: BaseText(
                              value: row.secondary,
                              showTranslation: false,
                              style: regularTextStyle(
                                fontSize: fontSize13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 82,
                            child: _numCell('${row.total}', AppColors.textPrimary),
                          ),
                          SizedBox(
                            width: 92,
                            child: _numCell(
                              '${row.delivered}',
                              AppColors.delivered,
                            ),
                          ),
                          SizedBox(
                            width: 82,
                            child: _numCell('${row.pending}', AppColors.pending),
                          ),
                          SizedBox(
                            width: 98,
                            child: _numCell(
                              '${row.notDelivered}',
                              AppColors.notDelivered,
                            ),
                          ),
                          SizedBox(
                            width: 110,
                            child: _numCell(
                              '${row.successRate.toStringAsFixed(1)}%',
                              AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _header(String text, {bool alignEnd = false}) {
    return BaseText(
      value: text,
      showTranslation: false,
      textAlign: alignEnd ? TextAlign.right : TextAlign.left,
      style: boldTextStyle(
        fontSize: fontSize12,
        color: AppColors.textSecondary,
      ),
    );
  }

  Widget _numCell(String text, Color color) {
    return BaseText(
      value: text,
      showTranslation: false,
      textAlign: TextAlign.right,
      style: boldTextStyle(fontSize: fontSize13, color: color),
    );
  }
}

class _PerfRowData {
  const _PerfRowData({
    required this.id,
    required this.primary,
    required this.secondary,
    required this.total,
    required this.delivered,
    required this.pending,
    required this.notDelivered,
    required this.successRate,
  });

  final String id;
  final String primary;
  final String secondary;
  final int total;
  final int delivered;
  final int pending;
  final int notDelivered;
  final double successRate;
}
