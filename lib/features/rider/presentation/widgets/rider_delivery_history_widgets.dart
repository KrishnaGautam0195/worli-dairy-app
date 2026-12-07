import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/base_text.dart';
import '../../models/rider_delivery_history_item.dart';

/// Compact summary card at the top of Delivery History using static placeholders.
class RiderHistorySummaryCard extends StatelessWidget {
  const RiderHistorySummaryCard({super.key});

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
                  value: 'Static Summary',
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
          const Row(
            children: [
              Expanded(
                child: _HistorySummaryStatTile(
                  label: 'Total deliveries',
                  value: '12',
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: _HistorySummaryStatTile(
                  label: 'Delivered',
                  value: '9',
                  valueColor: AppColors.accent,
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: _HistorySummaryStatTile(
                  label: 'Not delivered',
                  value: '3',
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
        border: Border.all(
          color: AppColors.surface.withValues(alpha: 0.16),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
          const SizedBox(height: 4),
          BaseText(
            value: value,
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize20,
              color: valueColor ?? AppColors.surface,
            ),
          ),
        ],
      ),
    );
  }
}

/// Interactive visual date filter pills for Delivery History.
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
class RiderHistoryStatusBadge extends StatelessWidget {
  const RiderHistoryStatusBadge({super.key, required this.status});

  final RiderHistoryStatus status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: status.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: status.color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(status.icon, size: 14, color: status.color),
          const SizedBox(width: 5),
          BaseText(
            value: status.label,
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize12,
              color: status.color,
            ),
          ),
        ],
      ),
    );
  }
}

/// Clean card for a single Delivery History record.
class RiderDeliveryHistoryCard extends StatelessWidget {
  const RiderDeliveryHistoryCard({
    super.key,
    required this.record,
    required this.onTap,
  });

  final RiderDeliveryHistoryItem record;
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
                      value: '${record.deliveryDate} • ${record.deliveryTime}',
                      showTranslation: false,
                      style: semiBoldTextStyle(
                        fontSize: fontSize12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  RiderHistoryStatusBadge(status: record.status),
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
                      value: record.address,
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: record.products
                      .map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 3),
                          child: Row(
                            children: [
                              Expanded(
                                child: BaseText(
                                  value: item.productName,
                                  showTranslation: false,
                                  style: mediumTextStyle(
                                    fontSize: fontSize13,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              BaseText(
                                value: item.quantityUnit,
                                showTranslation: false,
                                style: boldTextStyle(
                                  fontSize: fontSize13,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
              if (record.status == RiderHistoryStatus.notDelivered &&
                  record.notDeliveredReason != null) ...[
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
                          value: 'Reason: ${record.notDeliveredReason}',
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
                    Icons.chevron_right_rounded,
                    size: 18,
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

/// Presentation-only bottom sheet displaying full details for a tapped history record.
class RiderDeliveryRecordDetailsSheet extends StatelessWidget {
  const RiderDeliveryRecordDetailsSheet({
    super.key,
    required this.record,
    required this.onClose,
  });

  final RiderDeliveryHistoryItem record;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 14),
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
                  RiderHistoryStatusBadge(status: record.status),
                ],
              ),
              const SizedBox(height: 12),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _DetailInfoBlock(
                        label: 'Customer Details',
                        primaryValue: record.customerName,
                        secondaryValue: record.customerPhone,
                      ),
                      const SizedBox(height: 10),
                      _DetailInfoBlock(
                        label: 'Delivery Date & Time',
                        primaryValue:
                            '${record.deliveryDate} at ${record.deliveryTime}',
                      ),
                      const SizedBox(height: 10),
                      _DetailInfoBlock(
                        label: 'Delivery Address',
                        primaryValue: record.address,
                      ),
                      const SizedBox(height: 12),
                      BaseText(
                        value: 'Product & Quantity Breakdown',
                        showTranslation: false,
                        style: boldTextStyle(
                          fontSize: fontSize13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          children: record.products
                              .map(
                                (item) => Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 4,
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: BaseText(
                                          value: item.productName,
                                          showTranslation: false,
                                          style: semiBoldTextStyle(
                                            fontSize: fontSize14,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ),
                                      BaseText(
                                        value: item.quantityUnit,
                                        showTranslation: false,
                                        style: boldTextStyle(
                                          fontSize: fontSize14,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                      if (record.status == RiderHistoryStatus.notDelivered &&
                          record.notDeliveredReason != null) ...[
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.notDelivered.withValues(
                              alpha: 0.08,
                            ),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.notDelivered.withValues(
                                alpha: 0.35,
                              ),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              BaseText(
                                value: 'Not-Delivered Reason',
                                showTranslation: false,
                                style: boldTextStyle(
                                  fontSize: fontSize11,
                                  color: AppColors.notDelivered,
                                ),
                              ),
                              const SizedBox(height: 3),
                              BaseText(
                                value: record.notDeliveredReason!,
                                showTranslation: false,
                                style: boldTextStyle(
                                  fontSize: fontSize14,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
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

class _DetailInfoBlock extends StatelessWidget {
  const _DetailInfoBlock({
    required this.label,
    required this.primaryValue,
    this.secondaryValue,
  });

  final String label;
  final String primaryValue;
  final String? secondaryValue;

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
            style: semiBoldTextStyle(
              fontSize: fontSize11,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          BaseText(
            value: primaryValue,
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize14,
              color: AppColors.textPrimary,
            ),
          ),
          if (secondaryValue != null) ...[
            const SizedBox(height: 2),
            BaseText(
              value: secondaryValue!,
              showTranslation: false,
              style: regularTextStyle(
                fontSize: fontSize13,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
