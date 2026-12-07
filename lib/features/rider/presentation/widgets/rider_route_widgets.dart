import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_shimmer.dart';
import '../../../../core/widgets/base_text.dart';
import '../../models/rider_route_presentation_item.dart';

/// Top summary card showing static route date and placeholder stop counts.
class RiderRouteProgressCard extends StatelessWidget {
  const RiderRouteProgressCard({
    super.key,
    required this.routeName,
    required this.datePlaceholder,
  });

  final String routeName;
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
            color: AppColors.primary.withValues(alpha: 0.16),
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
                  style: boldTextStyle(
                    fontSize: fontSize12,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: BaseText(
                  value: routeName,
                  textAlign: TextAlign.end,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: semiBoldTextStyle(
                    fontSize: fontSize13,
                    color: AppColors.surface,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          BaseText(
            value: 'Route Progress Summary (Placeholder)',
            style: semiBoldTextStyle(
              fontSize: fontSize15,
              color: AppColors.surface,
            ),
          ),
          const SizedBox(height: 10),
          // Static bar using placeholder indicator values only (no route math).
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: const LinearProgressIndicator(
              value: 0.35,
              minHeight: 8,
              backgroundColor: Color(0xFF286950),
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.accent),
            ),
          ),
          const SizedBox(height: 6),
          BaseText(
            value: 'Static UI progress placeholder — live counts sync with backend',
            style: regularTextStyle(
              fontSize: fontSize11,
              color: AppColors.surface.withValues(alpha: 0.85),
            ),
          ),
          const SizedBox(height: 14),
          const Row(
            children: [
              Expanded(
                child: _RouteStatTile(
                  label: 'Total Assigned',
                  value: '—',
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: _RouteStatTile(
                  label: 'Delivered',
                  value: '—',
                  valueColor: AppColors.accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Row(
            children: [
              Expanded(
                child: _RouteStatTile(
                  label: 'Pending',
                  value: '—',
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: _RouteStatTile(
                  label: 'Not Delivered',
                  value: '—',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RouteStatTile extends StatelessWidget {
  const _RouteStatTile({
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: regularTextStyle(
              fontSize: fontSize11,
              color: AppColors.surface.withValues(alpha: 0.88),
            ),
          ),
          const SizedBox(height: 2),
          BaseText(
            value: value,
            style: boldTextStyle(
              fontSize: fontSize18,
              color: valueColor ?? AppColors.surface,
            ),
          ),
        ],
      ),
    );
  }
}

/// High-contrast status badge for each delivery stop.
class RiderStopStatusBadge extends StatelessWidget {
  const RiderStopStatusBadge({super.key, required this.status});

  final RiderStopStatus status;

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
          Icon(status.icon, size: 15, color: status.color),
          const SizedBox(width: 5),
          BaseText(
            value: status.label,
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

/// Ordered delivery stop card designed for early-morning one-handed clarity.
class RiderStopCard extends StatelessWidget {
  const RiderStopCard({
    super.key,
    required this.stop,
    required this.onViewDetails,
    required this.onOpenMaps,
  });

  final RiderStopPresentationItem stop;
  final VoidCallback onViewDetails;
  final VoidCallback onOpenMaps;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: BaseText(
                  value: 'Stop #${stop.stopNumber}',
                  style: boldTextStyle(
                    fontSize: fontSize13,
                    color: AppColors.surface,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: RiderStopStatusBadge(status: stop.status),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          BaseText(
            value: stop.customerNamePlaceholder,
            style: boldTextStyle(
              fontSize: fontSize16,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 2),
                child: Icon(
                  Icons.location_on_outlined,
                  size: 18,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: BaseText(
                  value: stop.addressPlaceholder,
                  style: regularTextStyle(
                    fontSize: fontSize14,
                    color: AppColors.textSecondary,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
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
                  value: 'Products & Quantities',
                  style: semiBoldTextStyle(
                    fontSize: fontSize12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                ...stop.products.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: BaseText(
                            value: item.productName,
                            style: mediumTextStyle(
                              fontSize: fontSize14,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        BaseText(
                          value: item.quantityUnit,
                          style: boldTextStyle(
                            fontSize: fontSize14,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          // Highlighted delivery instruction box for dawn visibility.
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.24),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.accent,
                width: 1.2,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 1),
                  child: Icon(
                    Icons.campaign_rounded,
                    size: 18,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BaseText(
                        value: 'Delivery Instruction',
                        style: boldTextStyle(
                          fontSize: fontSize11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      BaseText(
                        value: stop.deliveryInstruction,
                        style: boldTextStyle(
                          fontSize: fontSize14,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 46,
                  child: OutlinedButton.icon(
                    onPressed: onOpenMaps,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                    icon: const Icon(Icons.map_outlined, size: 18),
                    label: Text(
                      'Open in Maps',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: semiBoldTextStyle(
                        fontSize: fontSize13,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppButton(
                  text: 'View Details',
                  height: 46,
                  borderRadius: 12,
                  onPressed: onViewDetails,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Empty-state card used for No route assigned and No delivery stops available.
class RiderRouteMessageStateCard extends StatelessWidget {
  const RiderRouteMessageStateCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    this.badgeText,
  });

  final IconData icon;
  final String title;
  final String description;
  final String? badgeText;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, size: 28, color: AppColors.primary),
          ),
          const SizedBox(height: 14),
          BaseText(
            value: title,
            textAlign: TextAlign.center,
            style: boldTextStyle(
              fontSize: fontSize18,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          BaseText(
            value: description,
            textAlign: TextAlign.center,
            style: regularTextStyle(
              fontSize: fontSize14,
              color: AppColors.textSecondary,
              height: 1.45,
            ),
          ),
          if (badgeText != null) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(999),
              ),
              child: BaseText(
                value: badgeText!,
                style: semiBoldTextStyle(
                  fontSize: fontSize12,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Static loading state placeholder reusing AppShimmer.
class RiderRouteLoadingPlaceholder extends StatelessWidget {
  const RiderRouteLoadingPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BaseText(
            value: 'Route loading placeholder',
            style: boldTextStyle(
              fontSize: fontSize16,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          BaseText(
            value: 'Static skeleton state for route loading before backend data arrives.',
            style: regularTextStyle(
              fontSize: fontSize13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          const AppShimmer(height: 92, borderRadius: 14),
          const SizedBox(height: 12),
          const AppShimmer(height: 136, borderRadius: 14),
          const SizedBox(height: 12),
          const AppShimmer(height: 136, borderRadius: 14),
        ],
      ),
    );
  }
}
