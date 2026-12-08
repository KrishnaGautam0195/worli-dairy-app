import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/font_sizes.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../../../core/widgets/base_text.dart';
import '../models/admin_demand_model.dart';

/// Breaks down demand sources (Subscriptions, Add-ons, Skips/Pauses, Final Demand).
class DemandSourceBreakdown extends StatelessWidget {
  const DemandSourceBreakdown({
    super.key,
    required this.items,
  });

  final List<AdminDemandProductItem> items;

  @override
  Widget build(BuildContext context) {
    final recurringTotals = groupDemandQuantitiesByUnit(
      items,
      selector: (item) => item.subscriptionQuantity,
    );
    final addOnTotals = groupDemandQuantitiesByUnit(
      items,
      selector: (item) => item.addOnQuantity,
    );
    final skipsTotals = groupDemandQuantitiesByUnit(
      items,
      selector: (item) => item.skipsAndPausesMagnitude,
    );
    final finalTotals = groupDemandQuantitiesByUnit(
      items,
      selector: (item) => item.finalQuantity,
    );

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
            value: 'Demand Source Breakdown',
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize18,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 3),
          BaseText(
            value:
                'How sample demand is composed from recurring plans, add-ons, and skips/pauses (units kept separate).',
            showTranslation: false,
            style: regularTextStyle(
              fontSize: fontSize12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth < 580
                  ? 1
                  : (constraints.maxWidth >= 980 ? 4 : 2);
              const spacing = 12.0;
              final cardWidth = columns == 1
                  ? constraints.maxWidth
                  : (constraints.maxWidth - (spacing * (columns - 1))) /
                        columns;

              final cards = [
                _SourceBlock(
                  badge: 'A',
                  title: 'Recurring Subscriptions',
                  description:
                      'Active subscriptions scheduled for the selected date.',
                  totalsSummary: formatUnitTotalsSummary(recurringTotals),
                  color: AppColors.primary,
                ),
                _SourceBlock(
                  badge: 'B',
                  title: 'One-Time Add-ons',
                  description:
                      'Extra quantities requested for the delivery date.',
                  totalsSummary: formatUnitTotalsSummary(addOnTotals),
                  color: AppColors.info,
                ),
                _SourceBlock(
                  badge: 'C',
                  title: 'Skips and Pauses',
                  description:
                      'Quantities deducted from skips or paused plans.',
                  totalsSummary: '- ${formatUnitTotalsSummary(skipsTotals)}',
                  color: AppColors.error,
                ),
                _SourceBlock(
                  badge: 'D',
                  title: 'Final Demand',
                  description:
                      'Net procurement requirement after adjustments.',
                  totalsSummary: formatUnitTotalsSummary(finalTotals),
                  color: AppColors.delivered,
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
          ),
          if (items.isNotEmpty) ...[
            const SizedBox(height: 18),
            const Divider(height: 1, color: AppColors.border),
            const SizedBox(height: 14),
            BaseText(
              value: 'Product-Wise Source Mix (Static Preview)',
              showTranslation: false,
              style: boldTextStyle(
                fontSize: fontSize13,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            ...items.map((item) => _ProductMixBar(item: item)),
          ],
        ],
      ),
    );
  }
}

class _SourceBlock extends StatelessWidget {
  const _SourceBlock({
    required this.badge,
    required this.title,
    required this.description,
    required this.totalsSummary,
    required this.color,
  });

  final String badge;
  final String title;
  final String description;
  final String totalsSummary;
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
          Row(
            children: [
              Container(
                width: 24,
                height: 24,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: BaseText(
                  value: badge,
                  showTranslation: false,
                  style: boldTextStyle(fontSize: fontSize12, color: color),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: BaseText(
                  value: title,
                  showTranslation: false,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: boldTextStyle(
                    fontSize: fontSize13,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          BaseText(
            value: totalsSummary,
            showTranslation: false,
            style: boldTextStyle(fontSize: fontSize14, color: color),
          ),
          const SizedBox(height: 4),
          BaseText(
            value: description,
            showTranslation: false,
            style: regularTextStyle(
              fontSize: fontSize11,
              color: AppColors.textSecondary,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductMixBar extends StatelessWidget {
  const _ProductMixBar({required this.item});

  final AdminDemandProductItem item;

  @override
  Widget build(BuildContext context) {
    final gross = item.subscriptionQuantity + item.addOnQuantity;
    final subRatio = gross <= 0 ? 1.0 : (item.subscriptionQuantity / gross);
    final addRatio = gross <= 0 ? 0.0 : (item.addOnQuantity / gross);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 4,
            alignment: WrapAlignment.spaceBetween,
            children: [
              BaseText(
                value: item.productName,
                showTranslation: false,
                style: semiBoldTextStyle(
                  fontSize: fontSize12,
                  color: AppColors.textPrimary,
                ),
              ),
              BaseText(
                value:
                    'Sub: ${formatDemandWithUnit(item.subscriptionQuantity, item.unit)}  •  Add-ons: +${formatDemandWithUnit(item.addOnQuantity, item.unit)}  •  Skips: ${formatDemandNumber(item.adjustmentsQuantity)} ${item.unit}  →  Final: ${formatDemandWithUnit(item.finalQuantity, item.unit)}',
                showTranslation: false,
                style: regularTextStyle(
                  fontSize: fontSize11,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: SizedBox(
              height: 8,
              child: Row(
                children: [
                  if (subRatio > 0)
                    Expanded(
                      flex: (subRatio * 1000).round().clamp(1, 1000),
                      child: Container(color: AppColors.primary),
                    ),
                  if (addRatio > 0)
                    Expanded(
                      flex: (addRatio * 1000).round().clamp(1, 1000),
                      child: Container(color: AppColors.accent),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
