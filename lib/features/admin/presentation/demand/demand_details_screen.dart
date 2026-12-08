import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/base_text.dart';
import '../../admin_navigation/admin_layout.dart';
import '../../models/admin_dashboard_models.dart';
import 'models/admin_demand_model.dart';
import 'widgets/demand_status_badge.dart';

/// Product-level Demand Details view showing component breakdown and dummy customer lines.
class AdminDemandDetailsScreen extends StatelessWidget {
  const AdminDemandDetailsScreen({
    super.key,
    required this.sheet,
    required this.item,
  });

  final AdminDemandSheetSnapshot sheet;
  final AdminDemandProductItem item;

  @override
  Widget build(BuildContext context) {
    return AdminLayout(
      activeSection: AdminNavSection.demand,
      onSelectSection: (section) {
        if (section == AdminNavSection.demand) {
          Navigator.of(context).pop();
          return;
        }
        Get.toNamed(section.route);
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth >= 900;
          final isMobile = constraints.maxWidth < 640;

          return SingleChildScrollView(
            padding: EdgeInsets.all(isMobile ? 16 : 24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1180),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        key: const Key('admin_demand_details_back'),
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(
                          Icons.arrow_back_rounded,
                          size: 18,
                          color: AppColors.primary,
                        ),
                        label: BaseText(
                          value: 'Back to Demand Sheet',
                          showTranslation: false,
                          style: semiBoldTextStyle(
                            fontSize: fontSize13,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildOverviewHeader(isMobile: isMobile),
                    const SizedBox(height: 16),
                    _buildComponentMetrics(
                      isDesktop: isDesktop,
                      isMobile: isMobile,
                    ),
                    const SizedBox(height: 16),
                    _buildCustomerBreakdownSection(isDesktop: isDesktop),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildOverviewHeader({required bool isMobile}) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 22),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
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
                    value: item.productName,
                    showTranslation: false,
                    style: boldTextStyle(
                      fontSize: isMobile ? fontSize20 : fontSize24,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  BaseText(
                    value:
                        '${item.category} • Unit: ${item.unit} • ${sheet.dateLabel}',
                    showTranslation: false,
                    style: mediumTextStyle(
                      fontSize: fontSize13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              DemandStatusBadge(status: sheet.status),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.inventory_outlined,
                  size: 18,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: BaseText(
                    value: 'Packing Note: ${item.packingNote}',
                    showTranslation: false,
                    style: regularTextStyle(
                      fontSize: fontSize13,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComponentMetrics({
    required bool isDesktop,
    required bool isMobile,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = isMobile ? 1 : (isDesktop ? 4 : 2);
        const spacing = 12.0;
        final width = columns == 1
            ? constraints.maxWidth
            : (constraints.maxWidth - (spacing * (columns - 1))) / columns;

        final tiles = [
          _FormulaTile(
            label: 'Subscription Demand',
            value: formatDemandWithUnit(item.subscriptionQuantity, item.unit),
            color: AppColors.primary,
          ),
          _FormulaTile(
            label: 'One-Time Add-on Demand',
            value: '+${formatDemandWithUnit(item.addOnQuantity, item.unit)}',
            color: AppColors.info,
          ),
          _FormulaTile(
            label: 'Skipped / Paused Quantity',
            value: formatDemandWithUnit(item.adjustmentsQuantity, item.unit),
            color: item.adjustmentsQuantity < 0
                ? AppColors.error
                : AppColors.textSecondary,
          ),
          _FormulaTile(
            label: 'Final Required Quantity',
            value: formatDemandWithUnit(item.finalQuantity, item.unit),
            color: AppColors.delivered,
          ),
        ];

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: tiles
              .map((tile) => SizedBox(width: width, child: tile))
              .toList(),
        );
      },
    );
  }

  Widget _buildCustomerBreakdownSection({required bool isDesktop}) {
    final lines = item.customerBreakdown;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BaseText(
            value: 'Sample Customer-Level Breakdown',
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize17,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 3),
          BaseText(
            value:
                'Illustrative fictional customer entries showing how subscriptions, add-ons, and skips compose demand.',
            showTranslation: false,
            style: regularTextStyle(
              fontSize: fontSize12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          if (lines.isEmpty)
            BaseText(
              value: 'No sample customer breakdown lines for this item.',
              showTranslation: false,
              style: regularTextStyle(
                fontSize: fontSize13,
                color: AppColors.textSecondary,
              ),
            )
          else if (!isDesktop)
            Column(
              children: lines.map((line) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: BaseText(
                              value:
                                  '${line.customerName} (${line.customerId})',
                              showTranslation: false,
                              style: boldTextStyle(
                                fontSize: fontSize13,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          BaseText(
                            value: formatDemandWithUnit(
                              line.netQuantity,
                              item.unit,
                            ),
                            showTranslation: false,
                            style: boldTextStyle(
                              fontSize: fontSize13,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      BaseText(
                        value:
                            'Sub: ${formatDemandNumber(line.subscriptionQty)}  •  Add-on: +${formatDemandNumber(line.addOnQty)}  •  Adj: ${formatDemandNumber(line.adjustmentQty)}',
                        showTranslation: false,
                        style: regularTextStyle(
                          fontSize: fontSize12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      if (line.adjustmentReason != null) ...[
                        const SizedBox(height: 4),
                        BaseText(
                          value: 'Reason: ${line.adjustmentReason}',
                          showTranslation: false,
                          style: mediumTextStyle(
                            fontSize: fontSize12,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              }).toList(),
            )
          else
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    color: AppColors.background,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        SizedBox(width: 132, child: _header('Customer ID')),
                        Expanded(flex: 2, child: _header('Customer Name')),
                        SizedBox(
                          width: 96,
                          child: _header('Sub Qty', alignEnd: true),
                        ),
                        SizedBox(
                          width: 96,
                          child: _header('Add-on', alignEnd: true),
                        ),
                        SizedBox(
                          width: 96,
                          child: _header('Adj / Skip', alignEnd: true),
                        ),
                        Expanded(
                          flex: 3,
                          child: Padding(
                            padding: const EdgeInsets.only(left: 16),
                            child: _header('Adjustment Reason'),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1, color: AppColors.border),
                  ...lines.asMap().entries.map((entry) {
                    final index = entry.key;
                    final line = entry.value;
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        border: index == lines.length - 1
                            ? null
                            : const Border(
                                bottom: BorderSide(color: AppColors.border),
                              ),
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 132,
                            child: BaseText(
                              value: line.customerId,
                              showTranslation: false,
                              style: semiBoldTextStyle(
                                fontSize: fontSize12,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: BaseText(
                              value: line.customerName,
                              showTranslation: false,
                              style: boldTextStyle(
                                fontSize: fontSize13,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 96,
                            child: BaseText(
                              value: formatDemandWithUnit(
                                line.subscriptionQty,
                                item.unit,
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
                            width: 96,
                            child: BaseText(
                              value:
                                  '+${formatDemandWithUnit(line.addOnQty, item.unit)}',
                              showTranslation: false,
                              textAlign: TextAlign.right,
                              style: semiBoldTextStyle(
                                fontSize: fontSize13,
                                color: AppColors.info,
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 96,
                            child: BaseText(
                              value: formatDemandWithUnit(
                                line.adjustmentQty,
                                item.unit,
                              ),
                              showTranslation: false,
                              textAlign: TextAlign.right,
                              style: semiBoldTextStyle(
                                fontSize: fontSize13,
                                color: line.adjustmentQty < 0
                                    ? AppColors.error
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 3,
                            child: Padding(
                              padding: const EdgeInsets.only(left: 16),
                              child: BaseText(
                                value: line.adjustmentReason ?? 'Regular schedule',
                                showTranslation: false,
                                style: regularTextStyle(
                                  fontSize: fontSize12,
                                  color: AppColors.textSecondary,
                                ),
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
}

class _FormulaTile extends StatelessWidget {
  const _FormulaTile({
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
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BaseText(
            value: label,
            showTranslation: false,
            style: regularTextStyle(
              fontSize: fontSize12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          BaseText(
            value: value,
            showTranslation: false,
            style: boldTextStyle(fontSize: fontSize20, color: color),
          ),
        ],
      ),
    );
  }
}
