import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_shimmer.dart';
import '../../../../core/widgets/base_text.dart';
import '../../models/rider_delivery_history_item.dart';
import '../../models/rider_models.dart';

/// Compact summary card at the top of Delivery History computed from backend records.
class RiderHistorySummaryCard extends StatelessWidget {
  const RiderHistorySummaryCard({
    super.key,
    required this.totalCount,
    required this.deliveredCount,
    required this.notDeliveredCount,
    required this.periodLabel,
  });

  final int totalCount;
  final int deliveredCount;
  final int notDeliveredCount;
  final String periodLabel;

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
                  value: 'Delivery Overview',
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: fontSize15,
                    color: AppColors.surface,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: BaseText(
                  value: periodLabel,
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: fontSize11,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _HistorySummaryStatTile(
                  label: 'Total deliveries',
                  value: '$totalCount',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _HistorySummaryStatTile(
                  label: 'Delivered',
                  value: '$deliveredCount',
                  valueColor: AppColors.accent,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _HistorySummaryStatTile(
                  label: 'Not delivered',
                  value: '$notDeliveredCount',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HistorySummaryStatTile extends StatelessWidget {
  const _HistorySummaryStatTile({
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
        border: Border.all(color: AppColors.surface.withValues(alpha: 0.16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BaseText(
            value: value,
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize20,
              color: valueColor ?? AppColors.surface,
            ),
          ),
          const SizedBox(height: 2),
          BaseText(
            value: label,
            showTranslation: false,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: regularTextStyle(
              fontSize: fontSize11,
              color: AppColors.surface.withValues(alpha: 0.88),
            ),
          ),
        ],
      ),
    );
  }
}

/// Date filter chips (`Today`, `Yesterday`, `Last 7 days`, `Custom date range`).
class RiderHistoryFilterRow extends StatelessWidget {
  const RiderHistoryFilterRow({
    super.key,
    required this.selectedFilter,
    required this.customRangeLabel,
    required this.onSelectFilter,
  });

  final RiderHistoryDateFilter selectedFilter;
  final String? customRangeLabel;
  final ValueChanged<RiderHistoryDateFilter> onSelectFilter;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: RiderHistoryDateFilter.values.map((filter) {
            final isSelected = filter == selectedFilter;
            return InkWell(
              key: Key('history_filter_${filter.name}'),
              onTap: () => onSelectFilter(filter),
              borderRadius: BorderRadius.circular(999),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : AppColors.surface,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : AppColors.border,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (filter == RiderHistoryDateFilter.customRange) ...[
                      Icon(
                        Icons.date_range_rounded,
                        size: 15,
                        color: isSelected
                            ? AppColors.surface
                            : AppColors.primary,
                      ),
                      const SizedBox(width: 5),
                    ],
                    BaseText(
                      value: filter.label,
                      showTranslation: false,
                      style: semiBoldTextStyle(
                        fontSize: fontSize12,
                        color: isSelected
                            ? AppColors.surface
                            : AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
        if (selectedFilter == RiderHistoryDateFilter.customRange &&
            customRangeLabel != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.accent),
            ),
            child: BaseText(
              value: 'Selected range: $customRangeLabel',
              showTranslation: false,
              style: semiBoldTextStyle(
                fontSize: fontSize12,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// High-contrast status pill for Delivered and Not Delivered history records.
class RiderHistoryOutcomeBadge extends StatelessWidget {
  const RiderHistoryOutcomeBadge({super.key, required this.outcome});

  final RiderDeliveryOutcome outcome;

  @override
  Widget build(BuildContext context) {
    final color = outcome == RiderDeliveryOutcome.delivered
        ? AppColors.delivered
        : AppColors.notDelivered;
    final icon = outcome == RiderDeliveryOutcome.delivered
        ? Icons.check_circle_rounded
        : Icons.cancel_rounded;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          BaseText(
            value: outcome.label,
            showTranslation: false,
            style: boldTextStyle(fontSize: fontSize12, color: color),
          ),
        ],
      ),
    );
  }
}

/// Clean card for a single Delivery History record backed by `delivery_records`.
class RiderDeliveryHistoryCard extends StatelessWidget {
  const RiderDeliveryHistoryCard({
    super.key,
    required this.record,
    required this.onTap,
  });

  final RiderHistoryEntry record;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        key: Key('history_record_${record.id}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border, width: 1.2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: BaseText(
                      value: RiderIstTimeUtils.formatIstDateTime(
                        record.recordedAt,
                      ),
                      showTranslation: false,
                      style: semiBoldTextStyle(
                        fontSize: fontSize12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  RiderHistoryOutcomeBadge(outcome: record.outcome),
                ],
              ),
              const SizedBox(height: 10),
              BaseText(
                value: record.customerName,
                showTranslation: false,
                style: boldTextStyle(
                  fontSize: fontSize16,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 5),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Icon(
                      Icons.location_on_outlined,
                      size: 16,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: BaseText(
                      value: record.addressSummary,
                      showTranslation: false,
                      style: regularTextStyle(
                        fontSize: fontSize13,
                        color: AppColors.textSecondary,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: BaseText(
                        value: record.productName,
                        showTranslation: false,
                        style: mediumTextStyle(
                          fontSize: fontSize13,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    BaseText(
                      value: record.quantityUnitLabel,
                      showTranslation: false,
                      style: boldTextStyle(
                        fontSize: fontSize13,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: BaseText(
                      value: record.proofSummary,
                      showTranslation: false,
                      style: semiBoldTextStyle(
                        fontSize: fontSize11,
                        color: record.hasProof
                            ? AppColors.primary
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                  if (record.reconciliationStatus != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.info.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: BaseText(
                        value: 'Offline Sync: ${record.reconciliationStatus}',
                        showTranslation: false,
                        style: semiBoldTextStyle(
                          fontSize: fontSize11,
                          color: AppColors.info,
                        ),
                      ),
                    ),
                ],
              ),
              if (record.outcome == RiderDeliveryOutcome.notDelivered &&
                  record.failureReason != null &&
                  record.failureReason!.trim().isNotEmpty) ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.notDelivered.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColors.notDelivered.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        size: 16,
                        color: AppColors.notDelivered,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: BaseText(
                          value:
                              'Reason: ${RiderFailureReason.formatForDisplay(record.failureReason)}',
                          showTranslation: false,
                          style: semiBoldTextStyle(
                            fontSize: fontSize13,
                            color: AppColors.notDelivered,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  BaseText(
                    value: 'View record details',
                    showTranslation: false,
                    style: semiBoldTextStyle(
                      fontSize: fontSize12,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 13,
                    color: AppColors.primary,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bottom sheet displaying detailed delivery record info.
class RiderDeliveryRecordDetailsSheet extends StatelessWidget {
  const RiderDeliveryRecordDetailsSheet({
    super.key,
    required this.record,
    required this.onClose,
  });

  final RiderHistoryEntry record;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Material(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
        clipBehavior: Clip.antiAlias,
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.85,
          ),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: BaseText(
                      value: 'Delivery Record Details',
                      showTranslation: false,
                      style: boldTextStyle(
                        fontSize: fontSize18,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  RiderHistoryOutcomeBadge(outcome: record.outcome),
                ],
              ),
              const SizedBox(height: 12),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _HistoryDetailRow(
                        label: 'Customer',
                        value: record.customerName,
                      ),
                      const SizedBox(height: 8),
                      _HistoryDetailRow(
                        label: 'Recorded At (IST)',
                        value: RiderIstTimeUtils.formatIstDateTime(
                          record.recordedAt,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _HistoryDetailRow(
                        label: 'Delivery Address',
                        value: record.addressSummary,
                      ),
                      const SizedBox(height: 8),
                      _HistoryDetailRow(
                        label: 'Product & Quantity',
                        value:
                            '${record.productName} • ${record.quantityUnitLabel}',
                      ),
                      const SizedBox(height: 8),
                      _HistoryDetailRow(
                        label: 'Proof Availability',
                        value: record.proofSummary,
                      ),
                      if (record.latitude != null &&
                          record.longitude != null) ...[
                        const SizedBox(height: 8),
                        _HistoryDetailRow(
                          label: 'Recorded GPS',
                          value:
                              '${record.latitude!.toStringAsFixed(5)}, ${record.longitude!.toStringAsFixed(5)}',
                        ),
                      ],
                      if (record.failureReason != null &&
                          record.failureReason!.trim().isNotEmpty) ...[
                        const SizedBox(height: 8),
                        _HistoryDetailRow(
                          label: 'Not Delivered Reason',
                          value: RiderFailureReason.formatForDisplay(
                            record.failureReason,
                          ),
                          valueColor: AppColors.notDelivered,
                        ),
                      ],
                      if (record.failureNote != null &&
                          record.failureNote!.trim().isNotEmpty) ...[
                        const SizedBox(height: 8),
                        _HistoryDetailRow(
                          label: 'Note',
                          value: record.failureNote!,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              AppButton(
                text: 'Close',
                height: 46,
                borderRadius: 12,
                onPressed: onClose,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HistoryDetailRow extends StatelessWidget {
  const _HistoryDetailRow({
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
      width: double.infinity,
      padding: const EdgeInsets.all(12),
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
            style: mediumTextStyle(
              fontSize: fontSize11,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 3),
          BaseText(
            value: value,
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize13,
              color: valueColor ?? AppColors.textPrimary,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

class RiderHistoryLoadingPlaceholder extends StatelessWidget {
  const RiderHistoryLoadingPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const AppShimmer(height: 120, width: double.infinity, borderRadius: 18),
        const SizedBox(height: 14),
        ...List.generate(
          2,
          (_) => const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: AppShimmer(
              height: 132,
              width: double.infinity,
              borderRadius: 16,
            ),
          ),
        ),
      ],
    );
  }
}
