import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/app_shimmer.dart';
import '../../../../core/widgets/base_text.dart';
import '../../models/rider_load_summary_item.dart';
import '../../models/rider_models.dart';

/// Top overview card displaying delivery date and live calculated load totals.
class RiderLoadOverviewCard extends StatelessWidget {
  const RiderLoadOverviewCard({
    super.key,
    required this.dateLabel,
    required this.loadResult,
  });

  final String dateLabel;
  final RiderLoadCalculationResult loadResult;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.14),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: BaseText(
                  value: "Today's Required Stock",
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: fontSize17,
                    color: AppColors.surface,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: BaseText(
                  value: dateLabel,
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: fontSize11,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          BaseText(
            value: loadResult.excludedStopCount > 0
                ? 'Calculated from eligible route stops (${loadResult.excludedStopCount} cancelled/released excluded)'
                : 'Calculated directly from your assigned route stops',
            showTranslation: false,
            style: regularTextStyle(
              fontSize: fontSize12,
              color: AppColors.surface.withValues(alpha: 0.85),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _OverviewStatBox(
                  label: 'Total quantity',
                  value: '${loadResult.totalUnits}',
                  valueColor: AppColors.accent,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _OverviewStatBox(
                  label: 'Product & unit lines',
                  value: '${loadResult.distinctProducts}',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _OverviewStatBox(
                  label: 'Eligible stops',
                  value: '${loadResult.eligibleStopCount}',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OverviewStatBox extends StatelessWidget {
  const _OverviewStatBox({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.surface.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BaseText(
            value: value,
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize22,
              color: valueColor ?? AppColors.surface,
            ),
          ),
          const SizedBox(height: 3),
          BaseText(
            value: label,
            showTranslation: false,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: regularTextStyle(
              fontSize: fontSize11,
              color: AppColors.surface.withValues(alpha: 0.88),
              height: 1.25,
            ),
          ),
        ],
      ),
    );
  }
}

/// Warning banner if any stop on the assigned route lacks product/unit/quantity fields.
class RiderLoadIncompleteDataBanner extends StatelessWidget {
  const RiderLoadIncompleteDataBanner({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.accent),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            size: 18,
            color: AppColors.textPrimary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: BaseText(
              value: message,
              showTranslation: false,
              style: semiBoldTextStyle(
                fontSize: fontSize12,
                color: AppColors.textPrimary,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Local crate-loading checklist summary showing collected vs remaining items.
class RiderChecklistSummaryCard extends StatelessWidget {
  const RiderChecklistSummaryCard({
    super.key,
    required this.collectedCount,
    required this.pendingCount,
  });

  final int collectedCount;
  final int pendingCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BaseText(
            value: 'Hub Collection Checklist (Device Local)',
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize13,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _ChecklistPill(
                  label: 'Products collected',
                  count: '$collectedCount',
                  color: AppColors.delivered,
                  icon: Icons.check_circle_rounded,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ChecklistPill(
                  label: 'Products pending',
                  count: '$pendingCount',
                  color: AppColors.pending,
                  icon: Icons.schedule_rounded,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChecklistPill extends StatelessWidget {
  const _ChecklistPill({
    required this.label,
    required this.count,
    required this.color,
    required this.icon,
  });

  final String label;
  final String count;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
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
                    fontSize: fontSize11,
                    color: AppColors.textSecondary,
                  ),
                ),
                BaseText(
                  value: count,
                  showTranslation: false,
                  style: boldTextStyle(fontSize: fontSize18, color: color),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Product & unit load card computed from assigned backend stops.
class RiderLoadProductCard extends StatelessWidget {
  const RiderLoadProductCard({
    super.key,
    required this.item,
    required this.isCollected,
    required this.onToggleCollected,
  });

  final RiderCalculatedLoadItem item;
  final bool isCollected;
  final VoidCallback onToggleCollected;

  @override
  Widget build(BuildContext context) {
    final status = isCollected
        ? RiderLoadCollectionStatus.collected
        : RiderLoadCollectionStatus.pending;

    return Material(
      color: isCollected
          ? AppColors.delivered.withValues(alpha: 0.05)
          : AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        key: Key('load_item_${item.key}'),
        onTap: onToggleCollected,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isCollected ? AppColors.delivered : AppColors.border,
              width: isCollected ? 1.4 : 1.1,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: isCollected
                      ? AppColors.delivered.withValues(alpha: 0.14)
                      : AppColors.background,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Icon(
                  Icons.local_drink_rounded,
                  size: 26,
                  color: isCollected ? AppColors.delivered : AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BaseText(
                      value: item.productName,
                      showTranslation: false,
                      style: boldTextStyle(
                        fontSize: fontSize16,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        Container(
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
                            value: item.unit,
                            showTranslation: false,
                            style: semiBoldTextStyle(
                              fontSize: fontSize12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        Container(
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
                            value: '${item.stopCount} stop(s)',
                            showTranslation: false,
                            style: mediumTextStyle(
                              fontSize: fontSize11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: status.color.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: BaseText(
                            value: status.label,
                            showTranslation: false,
                            style: boldTextStyle(
                              fontSize: fontSize11,
                              color: status.color,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.accent.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        BaseText(
                          value: '${item.totalQuantity}',
                          showTranslation: false,
                          style: boldTextStyle(
                            fontSize: fontSize18,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        BaseText(
                          value: item.unit,
                          showTranslation: false,
                          style: semiBoldTextStyle(
                            fontSize: fontSize10,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Icon(status.icon, size: 20, color: status.color),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class RiderLoadLoadingPlaceholder extends StatelessWidget {
  const RiderLoadLoadingPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AppShimmer(height: 150, width: double.infinity, borderRadius: 18),
        const SizedBox(height: 14),
        ...List.generate(
          3,
          (_) => const Padding(
            padding: EdgeInsets.only(bottom: 10),
            child: AppShimmer(
              height: 82,
              width: double.infinity,
              borderRadius: 16,
            ),
          ),
        ),
      ],
    );
  }
}
