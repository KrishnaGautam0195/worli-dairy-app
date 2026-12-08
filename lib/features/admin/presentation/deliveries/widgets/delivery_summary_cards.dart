import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/font_sizes.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../../../core/widgets/base_text.dart';
import '../models/admin_delivery_model.dart';

/// Five summary KPI cards for Today's Delivery Monitoring.
class DeliverySummaryCards extends StatelessWidget {
  const DeliverySummaryCards({
    super.key,
    required this.sheet,
    required this.isMobile,
    required this.isDesktop,
  });

  final AdminDeliveryDateSheet sheet;
  final bool isMobile;
  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    final total = sheet.totalStops;
    final delivered = sheet.deliveredCount;
    final pending = sheet.pendingCount;
    final notDelivered = sheet.notDeliveredCount;
    final rate = sheet.completionPercent;

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = isMobile ? 1 : (isDesktop ? 5 : 2);
        const spacing = 12.0;
        final cardWidth = columns == 1
            ? constraints.maxWidth
            : (constraints.maxWidth - (spacing * (columns - 1))) / columns;

        final cards = [
          _KpiCard(
            icon: Icons.pin_drop_rounded,
            color: AppColors.primary,
            label: 'Total Delivery Stops',
            value: '$total',
            subtitle: '${sheet.routes.length} monitored routes',
          ),
          _KpiCard(
            icon: Icons.check_circle_rounded,
            color: AppColors.delivered,
            label: 'Delivered',
            value: '$delivered',
            subtitle: 'Completed stops',
          ),
          _KpiCard(
            icon: Icons.schedule_rounded,
            color: AppColors.pending,
            label: 'Pending',
            value: '$pending',
            subtitle: 'Awaiting completion',
          ),
          _KpiCard(
            icon: Icons.cancel_rounded,
            color: AppColors.notDelivered,
            label: 'Not Delivered',
            value: '$notDelivered',
            subtitle: 'Marked with reason',
          ),
          _CompletionCard(
            ratePercent: rate,
            delivered: delivered,
            total: total,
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

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
    required this.subtitle,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String value;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: color, size: 21),
          ),
          const SizedBox(width: 11),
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
                const SizedBox(height: 2),
                BaseText(
                  value: value,
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: fontSize20,
                    color: AppColors.textPrimary,
                  ),
                ),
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

class _CompletionCard extends StatelessWidget {
  const _CompletionCard({
    required this.ratePercent,
    required this.delivered,
    required this.total,
  });

  final double ratePercent;
  final int delivered;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BaseText(
            value: 'Completion Rate',
            showTranslation: false,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: mediumTextStyle(
              fontSize: fontSize12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          BaseText(
            value: '${ratePercent.toStringAsFixed(1)}%',
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize20,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: (ratePercent / 100).clamp(0.0, 1.0),
              minHeight: 7,
              backgroundColor: AppColors.background,
              color: AppColors.delivered,
            ),
          ),
          const SizedBox(height: 4),
          BaseText(
            value: '$delivered / $total stops delivered',
            showTranslation: false,
            style: regularTextStyle(
              fontSize: fontSize11,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
