import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/font_sizes.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../../../core/widgets/base_text.dart';
import '../models/admin_demand_model.dart';

/// Four responsive KPI cards for Demand Management with strict unit separation.
class DemandSummaryCards extends StatelessWidget {
  const DemandSummaryCards({
    super.key,
    required this.sheet,
    required this.visibleItems,
    required this.isMobile,
    required this.isDesktop,
  });

  final AdminDemandSheetSnapshot sheet;
  final List<AdminDemandProductItem> visibleItems;
  final bool isMobile;
  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    final unitTotals = groupDemandQuantitiesByUnit(
      visibleItems,
      selector: (item) => item.finalQuantity,
    );
    final addOnUnitTotals = groupDemandQuantitiesByUnit(
      visibleItems,
      selector: (item) => item.addOnQuantity,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = isMobile ? 1 : (isDesktop ? 4 : 2);
        const spacing = 12.0;
        final cardWidth = columns == 1
            ? constraints.maxWidth
            : (constraints.maxWidth - (spacing * (columns - 1))) / columns;

        final cards = [
          _DemandMetricCard(
            icon: Icons.inventory_2_rounded,
            accentColor: AppColors.primary,
            label: 'Total Products in Demand',
            value: '${visibleItems.length}',
            subtitle: 'SKUs in current view',
          ),
          _DemandMultiUnitMetricCard(
            icon: Icons.scale_rounded,
            accentColor: AppColors.delivered,
            label: 'Total Required Quantity',
            unitTotals: unitTotals,
            subtitle: 'Separated strictly by unit',
          ),
          _DemandMetricCard(
            icon: Icons.autorenew_rounded,
            accentColor: AppColors.info,
            label: 'Active Customer Subscriptions',
            value: '${sheet.activeCustomerSubscriptionsCount}',
            subtitle: 'Dummy plans for ${sheet.fileDateSlug}',
          ),
          _DemandMetricCard(
            icon: Icons.add_shopping_cart_rounded,
            accentColor: AppColors.reward,
            label: 'One-Time Add-ons',
            value: '${sheet.oneTimeAddOnOrdersCount}',
            subtitle: addOnUnitTotals.isEmpty
                ? '0 add-on qty'
                : formatUnitTotalsSummary(addOnUnitTotals),
          ),
        ];

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: cards
              .map((card) => SizedBox(width: cardWidth, child: card))
              .toList(),
        );
      },
    );
  }
}

class _DemandMetricCard extends StatelessWidget {
  const _DemandMetricCard({
    required this.icon,
    required this.accentColor,
    required this.label,
    required this.value,
    required this.subtitle,
  });

  final IconData icon;
  final Color accentColor;
  final String label;
  final String value;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: accentColor, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BaseText(
                  value: label,
                  showTranslation: false,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: mediumTextStyle(
                    fontSize: fontSize12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 3),
                BaseText(
                  value: value,
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: fontSize22,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                BaseText(
                  value: subtitle,
                  showTranslation: false,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: regularTextStyle(
                    fontSize: fontSize11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DemandMultiUnitMetricCard extends StatelessWidget {
  const _DemandMultiUnitMetricCard({
    required this.icon,
    required this.accentColor,
    required this.label,
    required this.unitTotals,
    required this.subtitle,
  });

  final IconData icon;
  final Color accentColor;
  final String label;
  final Map<String, double> unitTotals;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: accentColor, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BaseText(
                  value: label,
                  showTranslation: false,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: mediumTextStyle(
                    fontSize: fontSize12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                if (unitTotals.isEmpty)
                  BaseText(
                    value: '0',
                    showTranslation: false,
                    style: boldTextStyle(
                      fontSize: fontSize20,
                      color: AppColors.textPrimary,
                    ),
                  )
                else
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: unitTotals.entries.map((entry) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: BaseText(
                          value: formatDemandWithUnit(entry.value, entry.key),
                          showTranslation: false,
                          style: boldTextStyle(
                            fontSize: fontSize12,
                            color: AppColors.primary,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                const SizedBox(height: 4),
                BaseText(
                  value: subtitle,
                  showTranslation: false,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: regularTextStyle(
                    fontSize: fontSize11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
