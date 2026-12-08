import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/font_sizes.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../../../core/widgets/base_text.dart';
import '../models/admin_report_model.dart';
import 'report_charts.dart';

/// Revenue Analytics tab showing INR breakdowns, daily trend chart, and CSV export.
class RevenueReportSection extends StatelessWidget {
  const RevenueReportSection({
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
    final chartPoints = dataset.dailyRevenue
        .map(
          (p) => ReportVerticalBarPoint(
            label: p.shortLabel,
            value: p.netRevenueInr,
            tooltip:
                '${p.dateLabel}: ${formatReportInr(p.netRevenueInr)} (Sample)',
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
                        value: 'Revenue Analytics (Sample Figures)',
                        showTranslation: false,
                        style: boldTextStyle(
                          fontSize: fontSize18,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      BaseText(
                        value:
                            'Illustrative period metrics — not real accounting or financial settlement records.',
                        showTranslation: false,
                        style: regularTextStyle(
                          fontSize: fontSize12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  AppButton(
                    key: const Key('admin_report_export_revenue_btn'),
                    text: 'Export Revenue CSV',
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
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth < 560
                      ? 1
                      : (isDesktop ? 4 : 2);
                  const spacing = 12.0;
                  final cardWidth = columns == 1
                      ? constraints.maxWidth
                      : (constraints.maxWidth - (spacing * (columns - 1))) /
                            columns;

                  final items = [
                    _RevenuePill(
                      label: 'Total Revenue (Net Sample)',
                      value: formatReportInr(dataset.totalRevenueInr),
                      color: AppColors.primary,
                    ),
                    _RevenuePill(
                      label: 'Wallet Recharge Amount',
                      value: formatReportInr(dataset.walletRechargeTotal),
                      color: AppColors.delivered,
                    ),
                    _RevenuePill(
                      label: 'Delivery Collections',
                      value: formatReportInr(dataset.deliveryCollectionsTotal),
                      color: AppColors.info,
                    ),
                    _RevenuePill(
                      label: 'Discounts Applied',
                      value: '-${formatReportInr(dataset.discountsAppliedTotal)}',
                      color: AppColors.error,
                    ),
                  ];

                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: items
                        .map((item) => SizedBox(width: cardWidth, child: item))
                        .toList(),
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ReportVerticalTrendChart(
          title: 'Daily Revenue Trend Chart (Sample INR)',
          subtitle:
              'Net daily sample revenue across ${dataset.dailyRevenue.length} day(s)',
          points: chartPoints,
          primaryColor: AppColors.primary,
          primaryLegend: 'Net Revenue (INR)',
          maxValueFormatter: formatReportInr,
        ),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: isDesktop ? 920 : 720,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      color: AppColors.background,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 14,
                      ),
                      child: Row(
                        children: [
                          SizedBox(width: 150, child: _header('Date')),
                          SizedBox(
                            width: 160,
                            child: _header('Wallet Recharge', alignEnd: true),
                          ),
                          SizedBox(
                            width: 180,
                            child: _header('Delivery Collections', alignEnd: true),
                          ),
                          SizedBox(
                            width: 150,
                            child: _header('Discounts Applied', alignEnd: true),
                          ),
                          SizedBox(
                            width: 170,
                            child: _header('Net Revenue', alignEnd: true),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, color: AppColors.border),
                    ...dataset.dailyRevenue.asMap().entries.map((entry) {
                      final idx = entry.key;
                      final row = entry.value;
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          border: idx == dataset.dailyRevenue.length - 1
                              ? null
                              : const Border(
                                  bottom: BorderSide(color: AppColors.border),
                                ),
                        ),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 150,
                              child: BaseText(
                                value: row.dateLabel,
                                showTranslation: false,
                                style: semiBoldTextStyle(
                                  fontSize: fontSize13,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 160,
                              child: BaseText(
                                value: formatReportInr(row.walletRechargeInr),
                                showTranslation: false,
                                textAlign: TextAlign.right,
                                style: regularTextStyle(
                                  fontSize: fontSize13,
                                  color: AppColors.delivered,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 180,
                              child: BaseText(
                                value: formatReportInr(
                                  row.deliveryCollectionsInr,
                                ),
                                showTranslation: false,
                                textAlign: TextAlign.right,
                                style: regularTextStyle(
                                  fontSize: fontSize13,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 150,
                              child: BaseText(
                                value:
                                    '-${formatReportInr(row.discountsAppliedInr)}',
                                showTranslation: false,
                                textAlign: TextAlign.right,
                                style: regularTextStyle(
                                  fontSize: fontSize13,
                                  color: AppColors.error,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 170,
                              child: BaseText(
                                value: formatReportInr(row.netRevenueInr),
                                showTranslation: false,
                                textAlign: TextAlign.right,
                                style: boldTextStyle(
                                  fontSize: fontSize13,
                                  color: AppColors.primary,
                                ),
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
          ),
        ),
      ],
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
}

class _RevenuePill extends StatelessWidget {
  const _RevenuePill({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(14),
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
          const SizedBox(height: 4),
          BaseText(
            value: value,
            showTranslation: false,
            style: boldTextStyle(fontSize: fontSize18, color: color),
          ),
        ],
      ),
    );
  }
}
