import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/base_text.dart';
import '../../models/rider_load_summary_item.dart';

/// Top overview card displaying delivery date, heading, and static load summary counts.
class RiderLoadOverviewCard extends StatelessWidget {
  const RiderLoadOverviewCard({
    super.key,
    required this.datePlaceholder,
  });

  final String datePlaceholder;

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
                  value: datePlaceholder,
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
            value: 'Worli Dairy Hub Collection (Static UI Values)',
            showTranslation: false,
            style: regularTextStyle(
              fontSize: fontSize12,
              color: AppColors.surface.withValues(alpha: 0.85),
            ),
          ),
          const SizedBox(height: 14),
          const Row(
            children: [
              Expanded(
                child: _OverviewStatBox(
                  label: 'Total product units to collect',
                  value: '52',
                  valueColor: AppColors.accent,
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: _OverviewStatBox(
                  label: 'Different products',
                  value: '6',
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: _OverviewStatBox(
                  label: 'Assigned stops',
                  value: '18',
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
        border: Border.all(
          color: AppColors.surface.withValues(alpha: 0.18),
        ),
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

/// Local presentation-only checklist summary showing collected vs pending items.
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
            value: 'Collection Checklist Status (Local Preview)',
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
                  style: boldTextStyle(
                    fontSize: fontSize18,
                    color: color,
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

/// Product load card with placeholder image, variant, prominent quantity, and checklist toggle.
class RiderLoadProductCard extends StatelessWidget {
  const RiderLoadProductCard({
    super.key,
    required this.item,
    required this.isCollected,
    required this.onToggleCollected,
  });

  final RiderLoadSummaryItem item;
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
        key: Key('load_item_${item.id}'),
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
              // Product placeholder tile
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
                  item.icon,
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
                            value: item.variant,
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
              // Prominent required quantity + unit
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
                          value: '${item.requiredQuantity}',
                          showTranslation: false,
                          style: boldTextStyle(
                            fontSize: fontSize18,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        BaseText(
                          value: item.measurementUnit,
                          showTranslation: false,
                          style: semiBoldTextStyle(
                            fontSize: fontSize11,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 8),
              Checkbox(
                key: Key('load_checkbox_${item.id}'),
                value: isCollected,
                onChanged: (_) => onToggleCollected(),
                activeColor: AppColors.delivered,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Important reminder section for riders before departing the hub.
class RiderHubImportantInfoCard extends StatelessWidget {
  const RiderHubImportantInfoCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.accent),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.info_outline_rounded,
                size: 18,
                color: AppColors.textPrimary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: BaseText(
                  value: 'Important Hub Checklist Reminders',
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: fontSize14,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const _ReminderBullet(
            text: 'Verify product quantities before leaving the hub.',
          ),
          const SizedBox(height: 4),
          const _ReminderBullet(
            text: 'Check product variants and packaging seals carefully.',
          ),
          const SizedBox(height: 4),
          const _ReminderBullet(
            text: 'Contact the hub/admin immediately if there is a mismatch.',
          ),
        ],
      ),
    );
  }
}

class _ReminderBullet extends StatelessWidget {
  const _ReminderBullet({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Container(
            width: 5,
            height: 5,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: BaseText(
            value: text,
            showTranslation: false,
            style: regularTextStyle(
              fontSize: fontSize13,
              color: AppColors.textPrimary,
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }
}
