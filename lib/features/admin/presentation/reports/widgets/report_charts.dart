import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/font_sizes.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../../../core/widgets/base_text.dart';

/// Single vertical bar data item for trend charts.
class ReportVerticalBarPoint {
  const ReportVerticalBarPoint({
    required this.label,
    required this.value,
    required this.tooltip,
    this.secondaryValue = 0,
    this.tertiaryValue = 0,
  });

  final String label;
  final double value;
  final double secondaryValue;
  final double tertiaryValue;
  final String tooltip;

  double get combinedTotal => value + secondaryValue + tertiaryValue;
}

/// Responsive column chart supporting single-series (Revenue) and stacked (Deliveries).
class ReportVerticalTrendChart extends StatelessWidget {
  const ReportVerticalTrendChart({
    super.key,
    required this.title,
    required this.subtitle,
    required this.points,
    required this.primaryColor,
    required this.primaryLegend,
    this.secondaryColor,
    this.secondaryLegend,
    this.tertiaryColor,
    this.tertiaryLegend,
    required this.maxValueFormatter,
  });

  final String title;
  final String subtitle;
  final List<ReportVerticalBarPoint> points;
  final Color primaryColor;
  final String primaryLegend;
  final Color? secondaryColor;
  final String? secondaryLegend;
  final Color? tertiaryColor;
  final String? tertiaryLegend;
  final String Function(double maxVal) maxValueFormatter;

  @override
  Widget build(BuildContext context) {
    final maxVal = points.isEmpty
        ? 1.0
        : points
              .map((p) => p.combinedTotal)
              .reduce((a, b) => a > b ? a : b)
              .clamp(1.0, double.infinity);

    // Thin dense X-axis labels cleanly when displaying 15–31 days.
    final step = points.length > 16 ? 4 : (points.length > 9 ? 2 : 1);

    return Container(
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
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BaseText(
                    value: title,
                    showTranslation: false,
                    style: boldTextStyle(
                      fontSize: fontSize16,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  BaseText(
                    value: subtitle,
                    showTranslation: false,
                    style: regularTextStyle(
                      fontSize: fontSize12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              Wrap(
                spacing: 12,
                runSpacing: 6,
                children: [
                  _legendDot(primaryLegend, primaryColor),
                  if (secondaryLegend != null && secondaryColor != null)
                    _legendDot(secondaryLegend!, secondaryColor!),
                  if (tertiaryLegend != null && tertiaryColor != null)
                    _legendDot(tertiaryLegend!, tertiaryColor!),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (points.isEmpty)
            SizedBox(
              height: 150,
              child: Center(
                child: BaseText(
                  value: 'No chart data for selected period.',
                  showTranslation: false,
                  style: regularTextStyle(
                    fontSize: fontSize13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            )
          else
            Container(
              padding: const EdgeInsets.fromLTRB(12, 14, 12, 10),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      BaseText(
                        value: 'Peak: ${maxValueFormatter(maxVal)}',
                        showTranslation: false,
                        style: semiBoldTextStyle(
                          fontSize: fontSize11,
                          color: AppColors.primary,
                        ),
                      ),
                      BaseText(
                        value: '${points.length} day(s)',
                        showTranslation: false,
                        style: regularTextStyle(
                          fontSize: fontSize11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 168,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: points.asMap().entries.map((entry) {
                        final index = entry.key;
                        final point = entry.value;
                        final showLabel =
                            index % step == 0 || index == points.length - 1;
                        final totalHeight =
                            ((point.combinedTotal / maxVal) * 134).clamp(
                              4.0,
                              134.0,
                            );
                        final primaryH = point.combinedTotal <= 0
                            ? 4.0
                            : (totalHeight * (point.value / point.combinedTotal));
                        final secondaryH = point.combinedTotal <= 0
                            ? 0.0
                            : (totalHeight *
                                  (point.secondaryValue / point.combinedTotal));
                        final tertiaryH = point.combinedTotal <= 0
                            ? 0.0
                            : (totalHeight *
                                  (point.tertiaryValue / point.combinedTotal));

                        return Expanded(
                          child: Tooltip(
                            message: point.tooltip,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 2,
                                  ),
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      maxWidth: 28,
                                    ),
                                    child: ClipRRect(
                                      borderRadius: const BorderRadius.vertical(
                                        top: Radius.circular(5),
                                      ),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          if (tertiaryH > 0 &&
                                              tertiaryColor != null)
                                            Container(
                                              height: tertiaryH,
                                              color: tertiaryColor,
                                            ),
                                          if (secondaryH > 0 &&
                                              secondaryColor != null)
                                            Container(
                                              height: secondaryH,
                                              color: secondaryColor,
                                            ),
                                          Container(
                                            height: primaryH,
                                            color: primaryColor,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                SizedBox(
                                  height: 16,
                                  child: showLabel
                                      ? BaseText(
                                          value: point.label,
                                          showTranslation: false,
                                          maxLines: 1,
                                          overflow: TextOverflow.visible,
                                          style: regularTextStyle(
                                            fontSize: fontSize10,
                                            color: AppColors.textSecondary,
                                          ),
                                        )
                                      : const SizedBox.shrink(),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _legendDot(String text, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        BaseText(
          value: text,
          showTranslation: false,
          style: mediumTextStyle(
            fontSize: fontSize11,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

/// Horizontal bar item for product demand comparisons within matching units.
class ReportHorizontalBarItem {
  const ReportHorizontalBarItem({
    required this.label,
    required this.valueLabel,
    required this.numericValue,
    required this.groupUnit,
    required this.barColor,
  });

  final String label;
  final String valueLabel;
  final double numericValue;
  final String groupUnit;
  final Color barColor;
}

/// Horizontal comparison bar chart scaling within each measurement unit (`L`, `kg`, `pcs`).
class ReportHorizontalDemandChart extends StatelessWidget {
  const ReportHorizontalDemandChart({
    super.key,
    required this.title,
    required this.subtitle,
    required this.items,
  });

  final String title;
  final String subtitle;
  final List<ReportHorizontalBarItem> items;

  @override
  Widget build(BuildContext context) {
    final unitMax = <String, double>{};
    for (final item in items) {
      final current = unitMax[item.groupUnit] ?? 0.0;
      if (item.numericValue > current) {
        unitMax[item.groupUnit] = item.numericValue;
      }
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BaseText(
            value: title,
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize16,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          BaseText(
            value: subtitle,
            showTranslation: false,
            style: regularTextStyle(
              fontSize: fontSize12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          ...items.map((item) {
            final maxForUnit = (unitMax[item.groupUnit] ?? 1.0).clamp(
              1.0,
              double.infinity,
            );
            final fraction = (item.numericValue / maxForUnit).clamp(0.05, 1.0);

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      BaseText(
                        value: item.label,
                        showTranslation: false,
                        style: boldTextStyle(
                          fontSize: fontSize13,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      BaseText(
                        value: item.valueLabel,
                        showTranslation: false,
                        style: boldTextStyle(
                          fontSize: fontSize13,
                          color: item.barColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: SizedBox(
                      height: 10,
                      child: Stack(
                        children: [
                          Container(color: AppColors.background),
                          FractionallySizedBox(
                            widthFactor: fraction,
                            child: Container(
                              decoration: BoxDecoration(
                                color: item.barColor,
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
